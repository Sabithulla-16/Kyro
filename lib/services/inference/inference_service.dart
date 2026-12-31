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
    this.reusedTokens = 0,
    this.ttftMs = 0,
  });

  final double tokensPerSecond;
  final int generatedTokens;
  final int promptTokens;
  final int contextUsed;
  final int contextTotal;
  final int generationDurationMs;
  final int reusedTokens;
  final int ttftMs;

  double get contextUtilization =>
      contextTotal > 0 ? (contextUsed / contextTotal).clamp(0.0, 1.0) : 0.0;
}

@immutable
class GenerationRequest {
  const GenerationRequest({
    required this.messages,
    this.conversationId,
    this.systemPrompt,
    this.imagePath,
    this.contextLength,
    this.maxTokens = 512,
    this.temperature = 0.7,
    this.topP = 0.9,
    this.topK = 40,
    this.repetitionPenalty = 1.1,
  });

  final List<({String role, String content})> messages;
  final String? conversationId;
  final String? systemPrompt;
  final String? imagePath;
  final int? contextLength;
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

/// Manages local llama.cpp model lifecycle, chat template formatting (with
/// automatic system-role fallback for Gemma-like templates), real tokenizer
/// context budgeting, background-thread streaming via `NativeCallable.listener`,
/// and UTF-8 buffering.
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
  String? _lastConversationId;
  int? _lastEffectiveContextLength;
  int _loadedContextLength = 4096;
  DateTime _loadedAtDate = DateTime.now();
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
  int get loadedContextLength => _loadedContextLength;
  DateTime get loadedAtDate => _loadedAtDate;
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
        'The native runtime is not available on this platform.',
      );
    }
    if (!await File(modelPath).exists()) {
      throw InferenceException(
        'The model file could not be found on your device. Please re-download it.',
      );
    }

    // Fetch current date/time when loading a model (used in Kyro's system prompt).
    final loadTimestamp = DateTime.now();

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
            : 'Could not load this model. Try closing background apps or choosing a smaller quantization.',
      );
    }

    _loadedModelId = modelId;
    _lastConversationId = null;
    _lastEffectiveContextLength = null;
    _loadedContextLength = contextLength;
    _loadedAtDate = loadTimestamp;
    AppLogger.instance.info(
      'Inference',
      'Loaded model $modelId (ctx=$contextLength, threads=$threads, date=${loadTimestamp.toIso8601String()})',
    );
  }

  void unloadModel() {
    _bindings?.unloadModel();
    _loadedModelId = null;
    _lastConversationId = null;
    _lastEffectiveContextLength = null;
    _isGenerating = false;
  }

  void clearCache() {
    _bindings?.clearCache();
    _lastConversationId = null;
    _lastEffectiveContextLength = null;
  }

  void cancelGeneration() {
    _bindings?.cancel();
  }

  /// Counts tokens using the real loaded model tokenizer.
  /// Returns an approximate fallback only if no native library is loaded (tests/host).
  int countTokens(String text, {bool addSpecial = false}) {
    final b = _bindings;
    if (b == null || b.isLoaded() != 1) {
      return (text.length / 4).ceil();
    }
    final ptr = text.toNativeUtf8();
    try {
      final n = b.countTokens(ptr, addSpecial ? 1 : 0);
      return n >= 0 ? n : (text.length / 4).ceil();
    } finally {
      calloc.free(ptr);
    }
  }

  /// Trims oldest conversation turns so `systemPrompt + keptTurns + reservedReply`
  /// fits inside [contextLength]. Always preserves the system prompt and the
  /// latest user message; throws a clear message if the latest message alone
  /// exceeds the available context budget.
  ///
  /// When trimming is needed, drops several old turns at once (at least 25% of
  /// the available budget, or 2 full turns) so the prompt prefix remains stable
  /// across the next several messages for better KV cache reuse.
  List<({String role, String content})> trimMessagesToBudget({
    required List<({String role, String content})> turns,
    String? systemPrompt,
    required int contextLength,
    required int reserveForReply,
    required bool hasImage,
  }) {
    if (turns.isEmpty) return turns;
    final imageReserve = hasImage ? 280 : 0;
    final replyReserve = reserveForReply.clamp(128, contextLength ~/ 2);
    final sysTokens = (systemPrompt != null && systemPrompt.isNotEmpty)
        ? countTokens(systemPrompt) + 12
        : 0;
    final budget = contextLength - replyReserve - imageReserve - sysTokens - 24;

    final latest = turns.last;
    final latestTokens = countTokens(latest.content) + 8;
    if (budget <= 0 || latestTokens > budget) {
      throw InferenceException(
        'Your latest message is too long for this model\'s context window (${contextLength ~/ 1024}K tokens). '
        'Shorten your message or increase context length in Inference Settings.',
      );
    }

    // Check if everything fits without trimming.
    var totalTokens = 0;
    final turnTokens = <int>[];
    for (final turn in turns) {
      final t = countTokens(turn.content) + 8;
      turnTokens.add(t);
      totalTokens += t;
    }
    if (totalTokens <= budget) {
      return turns;
    }

    // Batch eviction target: leave ~25% headroom so the next several turns
    // reuse the same KV prefix without trimming on every single message.
    final targetBudget = (budget * 0.75).floor().clamp(latestTokens, budget);

    var used = latestTokens;
    final kept = <({String role, String content})>[latest];
    for (var i = turns.length - 2; i >= 0; i--) {
      final t = turnTokens[i];
      if (used + t > targetBudget) break;
      kept.insert(0, turns[i]);
      used += t;
    }
    // Ensure trimmed history never starts with an orphaned assistant turn.
    while (kept.length > 1 && kept.first.role == 'assistant') {
      kept.removeAt(0);
    }
    return kept;
  }

  /// Streams generated UTF-8 text chunks safely from the native worker thread.
  Stream<String> generateStream(GenerationRequest request) {
    final controller = StreamController<String>();
    final b = _bindings;
    if (b == null || b.isLoaded() != 1) {
      controller.addError(
        InferenceException('No model is loaded yet. Please select a model.'),
      );
      controller.close();
      return controller.stream;
    }

    final hasImage =
        request.imagePath != null && request.imagePath!.isNotEmpty && hasVision;

    // Clear KV cache explicitly when switching conversations, changing context
    // length, or running an image turn.
    final effectiveCtx =
        (request.contextLength != null && request.contextLength! > 0)
        ? request.contextLength!
        : _loadedContextLength;
    final switchedConversation =
        request.conversationId != null &&
        _lastConversationId != null &&
        request.conversationId != _lastConversationId;
    final changedContext =
        _lastEffectiveContextLength != null &&
        effectiveCtx != _lastEffectiveContextLength;
    if (switchedConversation || changedContext || hasImage) {
      b.clearCache();
    }
    _lastConversationId = request.conversationId;
    _lastEffectiveContextLength = effectiveCtx;

    // 1. Trim oldest turns using the REAL tokenizer to fit context window.
    final List<({String role, String content})> trimmedTurns;
    try {
      trimmedTurns = trimMessagesToBudget(
        turns: request.messages,
        systemPrompt: request.systemPrompt,
        contextLength:
            (request.contextLength != null && request.contextLength! > 0)
            ? request.contextLength!
            : _loadedContextLength,
        reserveForReply: request.maxTokens,
        hasImage: hasImage,
      );
    } catch (e) {
      controller.addError(e);
      controller.close();
      return controller.stream;
    }

    // 2. Attach media marker ONLY to the latest user turn when sending an image.
    final withMedia = hasImage
        ? [
            for (var i = 0; i < trimmedTurns.length; i++)
              i == trimmedTurns.length - 1
                  ? (
                      role: trimmedTurns[i].role,
                      content: '<__media__>\n${trimmedTurns[i].content}',
                    )
                  : trimmedTurns[i],
          ]
        : trimmedTurns;

    // 3. Apply model's own chat template, merging system prompt into the first
    //    user turn if the template rejects or drops the `system` role (e.g. Gemma).
    final prompt = _formatPromptWithSystemFallback(
      b,
      withMedia,
      systemPrompt: request.systemPrompt,
    );
    final promptPtr = prompt.toNativeUtf8();
    final imagePtr = hasImage ? request.imagePath!.toNativeUtf8() : ffi.nullptr;
    final utf8Buffer = Utf8StreamBuffer();
    _isGenerating = true;
    final genStartedAt = DateTime.now();
    var streamedTokens = 0;
    var lastMetricsPush = genStartedAt;
    var completed = false;
    var cleanedUp = false;

    late final ffi.NativeCallable<LmTokenCallbackNative> callable;

    void cleanupNative({String error = ''}) {
      if (cleanedUp) return;
      cleanedUp = true;
      _isGenerating = false;
      calloc.free(promptPtr);
      if (imagePtr != ffi.nullptr) calloc.free(imagePtr);
      callable.close();
      if (!controller.isClosed) {
        if (error.isNotEmpty && _lastMetrics.generatedTokens == 0) {
          AppLogger.instance.error('Inference', 'Generation error: $error');
          controller.addError(InferenceException(error));
        }
        controller.close();
      }
    }

    callable = ffi.NativeCallable<LmTokenCallbackNative>.listener((
      ffi.Pointer<ffi.Uint8> data,
      int len,
      int done,
    ) {
      if (len > 0 && data != ffi.nullptr) {
        final bytes = data.asTypedList(len).toList(growable: false);
        malloc.free(data);
        streamedTokens++;
        final text = utf8Buffer.add(bytes);
        if (text.isNotEmpty && !controller.isClosed) {
          controller.add(text);
        }
        final now = DateTime.now();
        if (now.difference(lastMetricsPush).inMilliseconds >= 250) {
          lastMetricsPush = now;
          final elapsedMs = now.difference(genStartedAt).inMilliseconds;
          metricsNotifier.value = InferenceMetrics(
            tokensPerSecond: elapsedMs > 0
                ? (streamedTokens * 1000.0) / elapsedMs
                : 0,
            generatedTokens: streamedTokens,
            promptTokens: _lastMetrics.promptTokens,
            contextUsed: _lastMetrics.promptTokens + streamedTokens,
            contextTotal: effectiveCtx,
            generationDurationMs: elapsedMs,
          );
        }
      }
      if (done != 0 && !completed) {
        completed = true;
        final tail = utf8Buffer.flush();
        if (tail.isNotEmpty && !controller.isClosed) {
          controller.add(tail);
        }
        _refreshMetrics(b);
        final err = b.lastError().toDartString();
        cleanupNative(error: err);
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
      final err = b.lastError().toDartString();
      cleanupNative(
        error: err.isNotEmpty
            ? err
            : 'Could not start generation. Please try again.',
      );
    }

    return controller.stream;
  }

  /// Formats messages using the model's GGUF chat template. If a template
  /// rejects or silently drops the `system` role (common on Gemma models),
  /// merges the system prompt into the first user message instead.
  String _formatPromptWithSystemFallback(
    LocalMindLlamaBindings b,
    List<({String role, String content})> messages, {
    String? systemPrompt,
  }) {
    final sys = systemPrompt?.trim();
    if (sys != null && sys.isNotEmpty) {
      final withSystem = [(role: 'system', content: sys), ...messages];
      final rendered = _tryApplyTemplate(b, withSystem);
      // Verify the template accepted AND preserved a recognizable slice of the system prompt.
      final probe = sys.length > 24 ? sys.substring(0, 24) : sys;
      if (rendered != null && rendered.contains(probe)) {
        return rendered;
      }

      // Fallback for templates without a system role (e.g. Gemma): merge into first user turn.
      final merged = List<({String role, String content})>.from(messages);
      final firstUserIdx = merged.indexWhere((m) => m.role == 'user');
      if (firstUserIdx >= 0) {
        merged[firstUserIdx] = (
          role: 'user',
          content: '$sys\n\n${merged[firstUserIdx].content}',
        );
      }
      final mergedRendered = _tryApplyTemplate(b, merged);
      if (mergedRendered != null) return mergedRendered;
      return _fallbackChatMl(withSystem);
    }

    return _tryApplyTemplate(b, messages) ?? _fallbackChatMl(messages);
  }

  String? _tryApplyTemplate(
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
      if (written > 0 && written < bufCapacity) {
        return outBuf.cast<Utf8>().toDartString(length: written);
      }
      return null;
    } finally {
      for (final ptr in allocatedPtrs) {
        calloc.free(ptr);
      }
      calloc.free(msgArray);
      calloc.free(outBuf);
    }
  }

  String _fallbackChatMl(List<({String role, String content})> messages) {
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
        reusedTokens: ptr.ref.reusedTokens,
        ttftMs: ptr.ref.ttftMs,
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
