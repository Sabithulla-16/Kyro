import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart';

typedef LmTokenCallbackNative =
    ffi.Void Function(
      ffi.Pointer<ffi.Uint8> data,
      ffi.Int32 len,
      ffi.Int32 done,
    );

final class LmMetricsNative extends ffi.Struct {
  @ffi.Double()
  external double tokensPerSecond;

  @ffi.Int32()
  external int generatedTokens;

  @ffi.Int32()
  external int promptTokens;

  @ffi.Int32()
  external int contextUsed;

  @ffi.Int32()
  external int contextTotal;

  @ffi.Int64()
  external int generationDurationMs;

  @ffi.Int32()
  external int reusedTokens;

  @ffi.Int64()
  external int ttftMs;
}

final class LmChatMessageNative extends ffi.Struct {
  external ffi.Pointer<Utf8> role;
  external ffi.Pointer<Utf8> content;
}

typedef LmInitC = ffi.Int32 Function();
typedef LmInitDart = int Function();

typedef LmVoidC = ffi.Void Function();
typedef LmVoidDart = void Function();

typedef LmStrC = ffi.Pointer<Utf8> Function();
typedef LmStrDart = ffi.Pointer<Utf8> Function();

typedef LmLoadModelC =
    ffi.Int32 Function(
      ffi.Pointer<Utf8> modelPath,
      ffi.Pointer<Utf8> mmprojPath,
      ffi.Int32 nCtx,
      ffi.Int32 nThreads,
      ffi.Int32 nGpuLayers,
    );
typedef LmLoadModelDart =
    int Function(
      ffi.Pointer<Utf8> modelPath,
      ffi.Pointer<Utf8> mmprojPath,
      int nCtx,
      int nThreads,
      int nGpuLayers,
    );

typedef LmApplyTemplateC =
    ffi.Int32 Function(
      ffi.Pointer<LmChatMessageNative> messages,
      ffi.Int32 messageCount,
      ffi.Int32 addAssistantPrefix,
      ffi.Pointer<Utf8> outBuf,
      ffi.Int32 outCapacity,
    );
typedef LmApplyTemplateDart =
    int Function(
      ffi.Pointer<LmChatMessageNative> messages,
      int messageCount,
      int addAssistantPrefix,
      ffi.Pointer<Utf8> outBuf,
      int outCapacity,
    );

typedef LmGenerateC =
    ffi.Int32 Function(
      ffi.Pointer<Utf8> prompt,
      ffi.Int32 maxTokens,
      ffi.Float temperature,
      ffi.Float topP,
      ffi.Int32 topK,
      ffi.Float repeatPenalty,
      ffi.Pointer<ffi.NativeFunction<LmTokenCallbackNative>> callback,
    );
typedef LmGenerateDart =
    int Function(
      ffi.Pointer<Utf8> prompt,
      int maxTokens,
      double temperature,
      double topP,
      int topK,
      double repeatPenalty,
      ffi.Pointer<ffi.NativeFunction<LmTokenCallbackNative>> callback,
    );

typedef LmGenerateWithImageC =
    ffi.Int32 Function(
      ffi.Pointer<Utf8> prompt,
      ffi.Pointer<Utf8> imagePath,
      ffi.Int32 maxTokens,
      ffi.Float temperature,
      ffi.Float topP,
      ffi.Int32 topK,
      ffi.Float repeatPenalty,
      ffi.Pointer<ffi.NativeFunction<LmTokenCallbackNative>> callback,
    );
typedef LmGenerateWithImageDart =
    int Function(
      ffi.Pointer<Utf8> prompt,
      ffi.Pointer<Utf8> imagePath,
      int maxTokens,
      double temperature,
      double topP,
      int topK,
      double repeatPenalty,
      ffi.Pointer<ffi.NativeFunction<LmTokenCallbackNative>> callback,
    );

typedef LmCountTokensC =
    ffi.Int32 Function(ffi.Pointer<Utf8> text, ffi.Int32 addSpecial);
typedef LmCountTokensDart =
    int Function(ffi.Pointer<Utf8> text, int addSpecial);

typedef LmGetMetricsC = ffi.Void Function(ffi.Pointer<LmMetricsNative> out);
typedef LmGetMetricsDart = void Function(ffi.Pointer<LmMetricsNative> out);

/// Flat C ABI bindings to `liblocalmind_llama.so`.
class LocalMindLlamaBindings {
  LocalMindLlamaBindings._(this._lib)
    : init = _lib.lookupFunction<LmInitC, LmInitDart>('lm_init'),
      dispose = _lib.lookupFunction<LmVoidC, LmVoidDart>('lm_dispose'),
      runtimeInfo = _lib.lookupFunction<LmStrC, LmStrDart>('lm_runtime_info'),
      loadModel = _lib.lookupFunction<LmLoadModelC, LmLoadModelDart>(
        'lm_load_model',
      ),
      unloadModel = _lib.lookupFunction<LmVoidC, LmVoidDart>('lm_unload_model'),
      clearCache = _lib.lookupFunction<LmVoidC, LmVoidDart>('lm_clear_cache'),
      isLoaded = _lib.lookupFunction<LmInitC, LmInitDart>('lm_is_loaded'),
      hasVision = _lib.lookupFunction<LmInitC, LmInitDart>('lm_has_vision'),
      applyChatTemplate = _lib
          .lookupFunction<LmApplyTemplateC, LmApplyTemplateDart>(
            'lm_apply_chat_template',
          ),
      generate = _lib.lookupFunction<LmGenerateC, LmGenerateDart>(
        'lm_generate',
      ),
      generateWithImage = _lib
          .lookupFunction<LmGenerateWithImageC, LmGenerateWithImageDart>(
            'lm_generate_with_image',
          ),
      cancel = _lib.lookupFunction<LmVoidC, LmVoidDart>('lm_cancel'),
      getMetrics = _lib.lookupFunction<LmGetMetricsC, LmGetMetricsDart>(
        'lm_get_metrics',
      ),
      countTokens = _lib.lookupFunction<LmCountTokensC, LmCountTokensDart>(
        'lm_count_tokens',
      ),
      lastError = _lib.lookupFunction<LmStrC, LmStrDart>('lm_last_error');

  // ignore: unused_field
  final ffi.DynamicLibrary _lib;

  final LmInitDart init;
  final LmVoidDart dispose;
  final LmStrDart runtimeInfo;
  final LmLoadModelDart loadModel;
  final LmVoidDart unloadModel;
  final LmVoidDart clearCache;
  final LmInitDart isLoaded;
  final LmInitDart hasVision;
  final LmApplyTemplateDart applyChatTemplate;
  final LmGenerateDart generate;
  final LmGenerateWithImageDart generateWithImage;
  final LmVoidDart cancel;
  final LmGetMetricsDart getMetrics;
  final LmCountTokensDart countTokens;
  final LmStrDart lastError;

  static LocalMindLlamaBindings? tryOpen() {
    for (final name in const ['libkyro_llama.so', 'liblocalmind_llama.so']) {
      try {
        final lib = ffi.DynamicLibrary.open(name);
        return LocalMindLlamaBindings._(lib);
      } catch (_) {
        // Try next candidate library name.
      }
    }
    return null;
  }
}
