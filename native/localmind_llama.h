#pragma once

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#if defined(_WIN32)
#define LM_EXPORT __declspec(dllexport)
#else
#define LM_EXPORT __attribute__((visibility("default")))
#endif

/// Callback receiving raw UTF-8 token bytes (may contain partial multi-byte UTF-8)
/// and a `done` flag (`1` when generation completes, `0` while streaming).
typedef void (*lm_token_callback)(const uint8_t* data, int32_t len, int32_t done);

typedef struct lm_metrics {
    double tokens_per_second;
    int32_t generated_tokens;
    int32_t prompt_tokens;
    int32_t context_used;
    int32_t context_total;
    int64_t generation_duration_ms;
    int32_t reused_tokens;
    int64_t ttft_ms;
} lm_metrics;

typedef struct lm_chat_message {
    const char* role;
    const char* content;
} lm_chat_message;

/// Initializes the llama.cpp backend once per process.
LM_EXPORT int32_t lm_init(void);

/// Releases backend resources.
LM_EXPORT void lm_dispose(void);

/// Returns a short version/commit string describing the embedded runtime.
LM_EXPORT const char* lm_runtime_info(void);

/// Loads a GGUF model (and optional `mmproj_path` for vision models).
/// Returns 0 on success, negative error code on failure.
LM_EXPORT int32_t lm_load_model(
    const char* model_path,
    const char* mmproj_path,
    int32_t n_ctx,
    int32_t n_threads,
    int32_t n_gpu_layers);

/// Unloads the current model and context safely (stops active generation first).
LM_EXPORT void lm_unload_model(void);

/// Clears the KV cache and tracked prefix tokens.
LM_EXPORT void lm_clear_cache(void);

/// Returns 1 if a model is currently loaded, 0 otherwise.
LM_EXPORT int32_t lm_is_loaded(void);

/// Returns 1 if the loaded model has an active multimodal projector.
LM_EXPORT int32_t lm_has_vision(void);

/// Formats messages using the loaded model's own GGUF chat template.
/// Writes up to `out_capacity - 1` bytes into `out_buf` and returns bytes written.
LM_EXPORT int32_t lm_apply_chat_template(
    const lm_chat_message* messages,
    int32_t message_count,
    int32_t add_assistant_prefix,
    char* out_buf,
    int32_t out_capacity);

/// Runs text generation on a background thread and streams raw UTF-8 bytes
/// to `callback`. Safe to call `lm_cancel()` from any thread.
LM_EXPORT int32_t lm_generate(
    const char* prompt,
    int32_t max_tokens,
    float temperature,
    float top_p,
    int32_t top_k,
    float repeat_penalty,
    lm_token_callback callback);

/// Runs multimodal (image + text) generation using libmtmd on a background thread.
/// `image_path` is decoded directly into RGB pixels and encoded via the loaded
/// vision projector. Prompt must contain `<__media__>` (inserted automatically
/// if missing).
LM_EXPORT int32_t lm_generate_with_image(
    const char* prompt,
    const char* image_path,
    int32_t max_tokens,
    float temperature,
    float top_p,
    int32_t top_k,
    float repeat_penalty,
    lm_token_callback callback);

/// Requests immediate cancellation of the active generation.
LM_EXPORT void lm_cancel(void);

/// Populates runtime metrics for the latest generation.
LM_EXPORT void lm_get_metrics(lm_metrics* out_metrics);

/// Returns the last error string (owned by native layer; do not free).
LM_EXPORT const char* lm_last_error(void);

/// Counts tokens for `text` using the currently loaded model's tokenizer.
/// Returns negative error code if no model is loaded.
LM_EXPORT int32_t lm_count_tokens(const char* text, int32_t add_special);

#ifdef __cplusplus
}
#endif
