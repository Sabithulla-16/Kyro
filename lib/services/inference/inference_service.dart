import 'dart:async';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/app_logger.dart';
import '../../core/utils/formatters.dart';
import 'ffi_bindings.dart';

@immutable
class InferenceMetrics {
  const InferenceMetrics({
    this.tokensPerSecond = 0,
    this.generatedTokens = 0,
    this.promptTokens = 0,
    this.contextUsed = 0,
    this.contextTotal = 0,
    this.generationDurationMs = 0,
  });

  final double tokensPerSecond;
  final int generatedTokens;
  final int promptTokens;
  final int contextUsed;
  final int contextTotal;
  final int generationDurationMs;

  double get contextUtilization =>
      contextTotal > 0 ? (contextUsed / contextTotal).clamp(0.0, 1.0) : 0.0;
}

@immutable
class GenerationRequest {
  const GenerationRequest({
    required this.messages,
    this.imagePath,
    this.maxTokens = 512,
    this.temperature = 0.7,
    this.topP = 0.9,
    this.topK = 40,
    this.repetitionPenalty = 1.1,
  });

  final List<({String role, String content})> messages;
  final String? imagePath;
  final int maxTokens;
  final double temperature;
  final double topP;
  final int topK;
  final double repetitionPenalty;
}

class InferenceException implements Exception {
  InferenceException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Manages local llama.cpp model lifecycle, chat template formatting,
/// background-thread streaming via `NativeCallable.listener`, and UTF-8 buffering.
class InferenceService {
  InferenceService() : _bindings = LocalMindLlamaBindings.tryOpen() {
    if (_bindings != null) {
      _bindings.init();
      AppLogger.instance.info('Inference', 'Loaded $runtimeInfoLabel');
    } else {
      AppLogger.instance.warning(
        'Inference',
        'Native library liblocalmind_llama.so not available on this platform.',
      );
    }
  }

  final LocalMindLlamaBindings? _bindings;
  String? _loadedModelId;
  bool _isGenerating = false;
  InferenceMetrics _lastMetrics = const InferenceMetrics();

  final ValueNotifier<InferenceMetrics> metricsNotifier = ValueNotifier(
    const InferenceMetrics(),
  );

  bool get isNativeAvailable => _bindings != null;
  bool get isLoaded => _bindings != null && _bindings.isLoaded() == 1;
  bool get isGenerating => _isGenerating;
  bool get hasVision => _bindings != null && _bindings.hasVision() == 1;
  String? get loadedModelId => _loadedModelId;
  InferenceMetrics get lastMetrics => _lastMetrics;

  String get runtimeInfoLabel => _bindings != null
      ? _bindings.runtimeInfo().toDartString()
      : 'Native runtime unavailable on host';

  Future<void> loadModel({
    required String modelId,
    required String modelPath,
    String? mmprojPath,
    int contextLength = 4096,
    int threads = 4,
    int gpuLayers = 0,
  }) async {
    final b = _bindings;
    if (b == null) {
      throw InferenceException(
        'The native llama.cpp library is not built for this platform. Run on Android arm64-v8a.',
      );
    }
    if (!await File(modelPath).exists()) {
      throw InferenceException('Model file not found on disk: $modelPath');
    }

    // Run the blocking llama_model_load_from_file + llama_init_from_model call
    // on a background isolate so the Flutter UI thread never freezes.
    final result = await Isolate.run(() {
      final workerBindings = LocalMindLlamaBindings.tryOpen();
      if (workerBindings == null) {
        return (code: -100, error: 'Failed to open liblocalmind_llama.so.');
      }
      final modelPtr = modelPath.toNativeUtf8();
      final mmprojPtr = (mmprojPath != null && mmprojPath.isNotEmpty)
          ? mmprojPath.toNativeUtf8()
          : ''.toNativeUtf8();
      try {
        final code = workerBindings.loadModel(
          modelPtr,
          mmprojPtr,
          contextLength,
          threads,
          gpuLayers,
        );
        final err = code != 0 ? workerBindings.lastError().toDartString() : '';
        return (code: code, error: err);
      } finally {
        calloc.free(modelPtr);
        calloc.free(mmprojPtr);
      }
    });

    if (result.code != 0) {
      AppLogger.instance.error(
        'Inference',
        'Load failed (code=${result.code}): ${result.error}',
      );
      throw InferenceException(
        result.error.isNotEmpty
            ? result.error
            : 'Failed to load model (error ${result.code}).',
      );
    }

    _loadedModelId = modelId;
    AppLogger.instance.info(
      'Inference',
      'Loaded model $modelId (ctx=$contextLength, threads=$threads)',
    );
  }

  void unloadModel() {
    _bindings?.unloadModel();
    _loadedModelId = null;
    _isGenerating = false;
  }

  void cancelGeneration() {
    _bindings?.cancel();
  }

  /// Streams generated UTF-8 text chunks safely from the native worker thread.
  Stream<String> generateStream(GenerationRequest request) {
    final controller = StreamController<String>();
    final b = _bindings;
    if (b == null || b.isLoaded() != 1) {
      controller.addError(
        InferenceException('No model is loaded in the local runtime.'),
      );
      controller.close();
      return controller.stream;
    }

    final hasImage =
        request.imagePath != null && request.imagePath!.isNotEmpty && hasVision;
    final rawMessages = hasImage
        ? [
            for (var i = 0; i < request.messages.length; i++)
              i == request.messages.length - 1
                  ? (
                      role: request.messages[i].role,
                      content: '<__media__>\n${request.messages[i].content}',
                    )
                  : request.messages[i],
          ]
        : request.messages;

    final prompt = _formatPromptWithModelTemplate(b, rawMessages);
    final promptPtr = prompt.toNativeUtf8();
    final imagePtr = hasImage ? request.imagePath!.toNativeUtf8() : ffi.nullptr;
    final utf8Buffer = Utf8StreamBuffer();
    _isGenerating = true;

    late final ffi.NativeCallable<LmTokenCallbackNative> callable;
    callable = ffi.NativeCallable<LmTokenCallbackNative>.listener((
      ffi.Pointer<ffi.Uint8> data,
      int len,
      int done,
    ) {
      if (len > 0 && data != ffi.nullptr) {
        // Copy bytes out of the native heap buffer, then immediately free it
        // (allocated via std::malloc in native/localmind_llama.cpp).
        final bytes = data.asTypedList(len).toList(growable: false);
        malloc.free(data);
        final text = utf8Buffer.add(bytes);
        if (text.isNotEmpty && !controller.isClosed) {
          controller.add(text);
        }
      }
      if (done != 0) {
        final tail = utf8Buffer.flush();
        if (tail.isNotEmpty && !controller.isClosed) {
          controller.add(tail);
        }
        _refreshMetrics(b);
        final err = b.lastError().toDartString();
        _isGenerating = false;
        calloc.free(promptPtr);
        if (imagePtr != ffi.nullptr) calloc.free(imagePtr);
        callable.close();
        if (!controller.isClosed) {
          if (err.isNotEmpty && _lastMetrics.generatedTokens == 0) {
            AppLogger.instance.error('Inference', 'Generation error: $err');
            controller.addError(InferenceException(err));
          }
          controller.close();
        }
      }
    });

    final startCode = hasImage
        ? b.generateWithImage(
            promptPtr,
            imagePtr,
            request.maxTokens,
            request.temperature,
            request.topP,
            request.topK,
            request.repetitionPenalty,
            callable.nativeFunction,
          )
        : b.generate(
            promptPtr,
            request.maxTokens,
            request.temperature,
            request.topP,
            request.topK,
            request.repetitionPenalty,
            callable.nativeFunction,
          );

    if (startCode != 0) {
      _isGenerating = false;
      final err = b.lastError().toDartString();
      calloc.free(promptPtr);
      if (imagePtr != ffi.nullptr) calloc.free(imagePtr);
      callable.close();
      controller.addError(
        InferenceException(
          err.isNotEmpty ? err : 'Failed to start generation ($startCode).',
        ),
      );
      controller.close();
    }

    return controller.stream;
  }

  String _formatPromptWithModelTemplate(
    LocalMindLlamaBindings b,
    List<({String role, String content})> messages,
  ) {
    final msgArray = calloc<LmChatMessageNative>(messages.length);
    final allocatedPtrs = <ffi.Pointer<Utf8>>[];
    const bufCapacity = 65536;
    final outBuf = calloc<ffi.Uint8>(bufCapacity);

    try {
      for (var i = 0; i < messages.length; i++) {
        final rolePtr = messages[i].role.toNativeUtf8();
        final contentPtr = messages[i].content.toNativeUtf8();
        allocatedPtrs
          ..add(rolePtr)
          ..add(contentPtr);
        msgArray[i].role = rolePtr;
        msgArray[i].content = contentPtr;
      }

      final written = b.applyChatTemplate(
        msgArray,
        messages.length,
        1,
        outBuf.cast<Utf8>(),
        bufCapacity,
      );
      if (written > 0) {
        return outBuf.cast<Utf8>().toDartString(length: written);
      }
    } finally {
      for (final ptr in allocatedPtrs) {
        calloc.free(ptr);
      }
      calloc.free(msgArray);
      calloc.free(outBuf);
    }

    // Fallback ChatML formatting if model lacks embedded GGUF template metadata.
    final sb = StringBuffer();
    for (final m in messages) {
      sb.writeln('<|im_start|>${m.role}\n${m.content}<|im_end|>');
    }
    sb.write('<|im_start|>assistant\n');
    return sb.toString();
  }

  void _refreshMetrics(LocalMindLlamaBindings b) {
    final ptr = calloc<LmMetricsNative>();
    try {
      b.getMetrics(ptr);
      _lastMetrics = InferenceMetrics(
        tokensPerSecond: ptr.ref.tokensPerSecond,
        generatedTokens: ptr.ref.generatedTokens,
        promptTokens: ptr.ref.promptTokens,
        contextUsed: ptr.ref.contextUsed,
        contextTotal: ptr.ref.contextTotal,
        generationDurationMs: ptr.ref.generationDurationMs,
      );
      metricsNotifier.value = _lastMetrics;
    } finally {
      calloc.free(ptr);
    }
  }

  void dispose() {
    _bindings?.dispose();
    metricsNotifier.dispose();
  }
}
