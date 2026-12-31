#include "localmind_llama.h"

#include "llama.h"
#include "mtmd.h"
#include "mtmd-helper.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#if defined(__ANDROID__)
#include <android/log.h>
#define LM_LOGI(...) __android_log_print(ANDROID_LOG_INFO, "KyroNative", __VA_ARGS__)
#define LM_LOGE(...) __android_log_print(ANDROID_LOG_ERROR, "KyroNative", __VA_ARGS__)
#else
#define LM_LOGI(...) ((void)0)
#define LM_LOGE(...) ((void)0)
#endif

namespace {

constexpr int32_t kDefaultBatchSize = 512;

struct RuntimeState {
    std::mutex mutex;
    bool initialized = false;
    llama_model* model = nullptr;
    llama_context* ctx = nullptr;
    mtmd_context* mtmd = nullptr;
    bool has_vision = false;
    int32_t n_ctx = 4096;
    int32_t n_batch = kDefaultBatchSize;
    int32_t n_threads = 4;

    // KV cache tracking (accessed while worker is joined / under state mutex,
    // or exclusively by the single active worker thread).
    std::vector<llama_token> cached_tokens;
    int32_t cached_n_ctx = 0;
    bool cache_valid = false;

    std::atomic<bool> generating{false};
    std::atomic<bool> cancel_requested{false};
    std::thread worker;

    std::mutex metrics_mutex;
    lm_metrics last_metrics{};

    std::mutex error_mutex;
    std::string last_error;
};

RuntimeState g_state;

void set_error(const std::string& msg) {
    std::lock_guard<std::mutex> lock(g_state.error_mutex);
    g_state.last_error = msg;
}

void join_worker_locked() {
    if (g_state.worker.joinable()) {
        g_state.cancel_requested.store(true);
        g_state.worker.join();
    }
    g_state.generating.store(false);
    g_state.cancel_requested.store(false);
}

void clear_cache_locked() {
    if (g_state.ctx != nullptr) {
        llama_memory_clear(llama_get_memory(g_state.ctx), true);
    }
    g_state.cached_tokens.clear();
    g_state.cache_valid = false;
}

void unload_locked() {
    join_worker_locked();
    g_state.cached_tokens.clear();
    g_state.cached_n_ctx = 0;
    g_state.cache_valid = false;
    if (g_state.mtmd != nullptr) {
        mtmd_free(g_state.mtmd);
        g_state.mtmd = nullptr;
    }
    if (g_state.ctx != nullptr) {
        llama_free(g_state.ctx);
        g_state.ctx = nullptr;
    }
    if (g_state.model != nullptr) {
        llama_model_free(g_state.model);
        g_state.model = nullptr;
    }
    g_state.has_vision = false;
}

/// Computes how many prefix tokens can be safely reused from the KV cache.
/// Always leaves at least the final prompt token to be re-evaluated so logits
/// for the first sampled token are fresh.
int32_t compute_reuse_prefix_len(
    const std::vector<llama_token>& cached,
    const std::vector<llama_token>& prompt,
    bool cache_valid,
    int32_t cached_n_ctx,
    int32_t current_n_ctx) {
    if (!cache_valid || cached_n_ctx != current_n_ctx || cached.empty() || prompt.size() <= 1) {
        return 0;
    }
    const size_t max_lcp = std::min(cached.size(), prompt.size());
    size_t lcp = 0;
    while (lcp < max_lcp && cached[lcp] == prompt[lcp]) {
        ++lcp;
    }
    const size_t max_reusable = prompt.size() - 1;
    return static_cast<int32_t>(std::min(lcp, max_reusable));
}

struct SamplingResult {
    bool decode_ok = true;
    std::vector<llama_token> decoded_tokens;
    int32_t generated = 0;
    int64_t ttft_ms = 0;
    int64_t total_ms = 0;
};

SamplingResult run_sampling_loop(
    llama_model* model,
    llama_context* ctx,
    int32_t n_prompt,
    int32_t reused_tokens,
    int32_t limit,
    float temperature,
    float top_p,
    int32_t top_k,
    float repeat_penalty,
    std::chrono::steady_clock::time_point start,
    lm_token_callback callback) {
    SamplingResult result;
    const llama_vocab* vocab = llama_model_get_vocab(model);
    llama_sampler* smpl = llama_sampler_chain_init(llama_sampler_chain_default_params());
    llama_sampler_chain_add(
        smpl,
        llama_sampler_init_penalties(llama_vocab_n_tokens(vocab), 64, repeat_penalty, 0.0f, 0.0f));
    if (temperature <= 0.0f) {
        llama_sampler_chain_add(smpl, llama_sampler_init_greedy());
    } else {
        llama_sampler_chain_add(smpl, llama_sampler_init_top_k(top_k > 0 ? top_k : 40));
        llama_sampler_chain_add(smpl, llama_sampler_init_top_p(top_p, 1));
        llama_sampler_chain_add(smpl, llama_sampler_init_temp(temperature));
        llama_sampler_chain_add(smpl, llama_sampler_init_dist(LLAMA_DEFAULT_SEED));
    }

    int32_t generated = 0;
    int64_t ttft_ms = 0;
    char piece_buf[256];

    while (generated < limit && !g_state.cancel_requested.load()) {
        llama_token token = llama_sampler_sample(smpl, ctx, -1);
        if (llama_vocab_is_eog(vocab, token)) {
            break;
        }

        if (generated == 0) {
            const auto first_now = std::chrono::steady_clock::now();
            ttft_ms = std::chrono::duration_cast<std::chrono::milliseconds>(first_now - start).count();
        }

        int32_t len = llama_token_to_piece(vocab, token, piece_buf, sizeof(piece_buf), 0, false);
        if (len > 0) {
            // Allocate a heap copy owned by the Dart NativeCallable.listener callback
            // because listener delivery is asynchronous across threads.
            uint8_t* heap_copy = static_cast<uint8_t*>(std::malloc(static_cast<size_t>(len)));
            if (heap_copy != nullptr) {
                std::memcpy(heap_copy, piece_buf, static_cast<size_t>(len));
                callback(heap_copy, len, 0);
            }
        }

        generated++;
        llama_batch batch = llama_batch_get_one(&token, 1);
        if (llama_decode(ctx, batch) != 0) {
            result.decode_ok = false;
            set_error("Inference stopped due to context limit or decode error.");
            break;
        }
        result.decoded_tokens.push_back(token);
    }

    llama_sampler_free(smpl);

    const auto end = std::chrono::steady_clock::now();
    const int64_t elapsed_ms =
        std::chrono::duration_cast<std::chrono::milliseconds>(end - start).count();
    result.generated = generated;
    result.ttft_ms = ttft_ms;
    result.total_ms = elapsed_ms;

    const double tps =
        elapsed_ms > 0 ? (generated * 1000.0) / static_cast<double>(elapsed_ms) : 0.0;

    {
        std::lock_guard<std::mutex> mlock(g_state.metrics_mutex);
        g_state.last_metrics.generated_tokens = generated;
        g_state.last_metrics.prompt_tokens = n_prompt;
        g_state.last_metrics.reused_tokens = reused_tokens;
        g_state.last_metrics.ttft_ms = ttft_ms;
        g_state.last_metrics.context_used = n_prompt + generated;
        g_state.last_metrics.context_total = g_state.n_ctx;
        g_state.last_metrics.generation_duration_ms = elapsed_ms;
        g_state.last_metrics.tokens_per_second = tps;
    }

    LM_LOGI(
        "Generation finished: generated=%d prompt=%d reused=%d ttft=%lldms total=%lldms (%.1f tok/s)",
        generated,
        n_prompt,
        reused_tokens,
        static_cast<long long>(ttft_ms),
        static_cast<long long>(elapsed_ms),
        tps);
    return result;
}

}  // namespace

extern "C" {

LM_EXPORT int32_t lm_init(void) {
    std::lock_guard<std::mutex> lock(g_state.mutex);
    if (!g_state.initialized) {
        llama_backend_init();
        g_state.initialized = true;
    }
    return 0;
}

LM_EXPORT void lm_dispose(void) {
    std::lock_guard<std::mutex> lock(g_state.mutex);
    unload_locked();
    if (g_state.initialized) {
        llama_backend_free();
        g_state.initialized = false;
    }
}

LM_EXPORT const char* lm_runtime_info(void) {
    return "llama.cpp + libmtmd (CPU, C ABI v2)";
}

LM_EXPORT int32_t lm_load_model(
    const char* model_path,
    const char* mmproj_path,
    int32_t n_ctx,
    int32_t n_threads,
    int32_t n_gpu_layers) {
    if (model_path == nullptr || model_path[0] == '\0') {
        set_error("Model path is empty.");
        return -1;
    }

    std::lock_guard<std::mutex> lock(g_state.mutex);
    if (!g_state.initialized) {
        llama_backend_init();
        g_state.initialized = true;
    }

    unload_locked();

    llama_model_params mparams = llama_model_default_params();
    mparams.n_gpu_layers = n_gpu_layers;

    llama_model* model = llama_model_load_from_file(model_path, mparams);
    if (model == nullptr) {
        set_error(std::string("Failed to load GGUF model: ") + model_path);
        return -2;
    }

    llama_context_params cparams = llama_context_default_params();
    cparams.n_ctx = static_cast<uint32_t>(n_ctx > 256 ? n_ctx : 2048);
    cparams.n_batch = static_cast<uint32_t>(kDefaultBatchSize);
    cparams.n_threads = n_threads > 0 ? n_threads : 4;
    cparams.n_threads_batch = cparams.n_threads;

    llama_context* ctx = llama_init_from_model(model, cparams);
    if (ctx == nullptr) {
        llama_model_free(model);
        set_error("Failed to create llama.cpp context (insufficient memory or invalid context length).");
        return -3;
    }

    mtmd_context* mtmd = nullptr;
    bool has_vision = false;
    if (mmproj_path != nullptr && mmproj_path[0] != '\0') {
        LM_LOGI("Initializing libmtmd from %s", mmproj_path);
        mtmd_context_params mtmd_params = mtmd_context_params_default();
        mtmd_params.use_gpu = (n_gpu_layers > 0);
        mtmd_params.n_threads = cparams.n_threads;
        mtmd_params.warmup = false;
        mtmd_params.print_timings = false;
        // Mobile-friendly cap so image encoding stays fast and fits mobile RAM.
        mtmd_params.image_max_tokens = 256;
        mtmd = mtmd_init_from_file(mmproj_path, model, mtmd_params);
        if (mtmd != nullptr && mtmd_support_vision(mtmd)) {
            has_vision = true;
            LM_LOGI("libmtmd vision initialized successfully");
        } else {
            if (mtmd != nullptr) {
                mtmd_free(mtmd);
                mtmd = nullptr;
            }
            LM_LOGE("libmtmd vision failed to initialize from %s", mmproj_path);
            set_error(std::string("Vision runtime failed to initialize from: ") + mmproj_path);
        }
    }

    g_state.model = model;
    g_state.ctx = ctx;
    g_state.mtmd = mtmd;
    g_state.n_ctx = static_cast<int32_t>(llama_n_ctx(ctx));
    g_state.n_batch = static_cast<int32_t>(llama_n_batch(ctx));
    if (g_state.n_batch <= 0) {
        g_state.n_batch = kDefaultBatchSize;
    }
    g_state.n_threads = cparams.n_threads;
    g_state.has_vision = has_vision;
    g_state.cached_tokens.clear();
    g_state.cached_n_ctx = g_state.n_ctx;
    g_state.cache_valid = false;
    if (has_vision || mmproj_path == nullptr || mmproj_path[0] == '\0') {
        set_error("");
    }
    return 0;
}

LM_EXPORT void lm_unload_model(void) {
    std::lock_guard<std::mutex> lock(g_state.mutex);
    unload_locked();
}

LM_EXPORT void lm_clear_cache(void) {
    std::lock_guard<std::mutex> lock(g_state.mutex);
    join_worker_locked();
    clear_cache_locked();
}

LM_EXPORT int32_t lm_is_loaded(void) {
    std::lock_guard<std::mutex> lock(g_state.mutex);
    return (g_state.model != nullptr && g_state.ctx != nullptr) ? 1 : 0;
}

LM_EXPORT int32_t lm_has_vision(void) {
    std::lock_guard<std::mutex> lock(g_state.mutex);
    return (g_state.mtmd != nullptr && g_state.has_vision) ? 1 : 0;
}

LM_EXPORT int32_t lm_apply_chat_template(
    const lm_chat_message* messages,
    int32_t message_count,
    int32_t add_assistant_prefix,
    char* out_buf,
    int32_t out_capacity) {
    if (messages == nullptr || message_count <= 0 || out_buf == nullptr || out_capacity <= 1) {
        return -1;
    }
    std::lock_guard<std::mutex> lock(g_state.mutex);
    if (g_state.model == nullptr) {
        set_error("No model loaded.");
        return -2;
    }

    const char* tmpl = llama_model_chat_template(g_state.model, nullptr);
    std::vector<llama_chat_message> chat_msgs;
    chat_msgs.reserve(static_cast<size_t>(message_count));
    for (int32_t i = 0; i < message_count; ++i) {
        chat_msgs.push_back({messages[i].role, messages[i].content});
    }

    int32_t written = llama_chat_apply_template(
        tmpl,
        chat_msgs.data(),
        chat_msgs.size(),
        add_assistant_prefix != 0,
        out_buf,
        out_capacity - 1);
    if (written < 0) {
        set_error("Chat template formatting failed.");
        return written;
    }
    if (written < out_capacity) {
        out_buf[written] = '\0';
    }
    return written;
}

LM_EXPORT int32_t lm_generate(
    const char* prompt,
    int32_t max_tokens,
    float temperature,
    float top_p,
    int32_t top_k,
    float repeat_penalty,
    lm_token_callback callback) {
    if (prompt == nullptr || callback == nullptr) {
        set_error("Invalid prompt or callback.");
        return -1;
    }

    std::lock_guard<std::mutex> lock(g_state.mutex);
    if (g_state.model == nullptr || g_state.ctx == nullptr) {
        set_error("No model is currently loaded.");
        return -2;
    }

    join_worker_locked();
    set_error("");
    g_state.cancel_requested.store(false);
    g_state.generating.store(true);

    std::string prompt_copy(prompt);
    llama_model* model = g_state.model;
    llama_context* ctx = g_state.ctx;
    const int32_t n_ctx = g_state.n_ctx;
    const int32_t n_batch = g_state.n_batch > 0 ? g_state.n_batch : kDefaultBatchSize;
    const int32_t limit = max_tokens > 0 ? max_tokens : 512;

    g_state.worker = std::thread([=]() {
        const auto start = std::chrono::steady_clock::now();
        const llama_vocab* vocab = llama_model_get_vocab(model);
        llama_memory_t mem = llama_get_memory(ctx);

        if (prompt_copy.size() > static_cast<size_t>(std::numeric_limits<int32_t>::max() - 16)) {
            set_error("Prompt is too large to tokenize.");
            g_state.generating.store(false);
            callback(nullptr, 0, 1);
            return;
        }
        const int32_t max_prompt_tokens = static_cast<int32_t>(prompt_copy.size()) + 16;
        std::vector<llama_token> prompt_tokens(static_cast<size_t>(max_prompt_tokens));
        int32_t n_prompt = llama_tokenize(
            vocab,
            prompt_copy.c_str(),
            static_cast<int32_t>(prompt_copy.size()),
            prompt_tokens.data(),
            max_prompt_tokens,
            true,
            true);
        if (n_prompt <= 0) {
            set_error("Prompt tokenization failed.");
            g_state.generating.store(false);
            callback(nullptr, 0, 1);
            return;
        }
        prompt_tokens.resize(static_cast<size_t>(n_prompt));

        int32_t prefix_len = compute_reuse_prefix_len(
            g_state.cached_tokens,
            prompt_tokens,
            g_state.cache_valid,
            g_state.cached_n_ctx,
            n_ctx);

        if (prefix_len > 0) {
            if (static_cast<size_t>(prefix_len) < g_state.cached_tokens.size()) {
                const bool rm_ok = llama_memory_seq_rm(mem, 0, prefix_len, -1);
                if (!rm_ok) {
                    LM_LOGI("llama_memory_seq_rm unsupported/failed at %d; clearing full KV cache", prefix_len);
                    llama_memory_clear(mem, true);
                    g_state.cached_tokens.clear();
                    g_state.cache_valid = false;
                    prefix_len = 0;
                }
            }
        } else {
            llama_memory_clear(mem, true);
            g_state.cached_tokens.clear();
            g_state.cache_valid = false;
        }

        const int32_t tokens_to_decode = n_prompt - prefix_len;
        LM_LOGI(
            "Prompt eval: prompt=%d reused=%d to_decode=%d n_batch=%d",
            n_prompt,
            prefix_len,
            tokens_to_decode,
            n_batch);

        // Decode prompt in chunks no larger than n_batch, checking cancellation between chunks.
        int32_t pos = prefix_len;
        bool decode_ok = true;
        bool cancelled = false;
        while (pos < n_prompt) {
            if (g_state.cancel_requested.load()) {
                cancelled = true;
                break;
            }
            const int32_t chunk = std::min(n_batch, n_prompt - pos);
            llama_batch batch = llama_batch_get_one(prompt_tokens.data() + pos, chunk);
            if (llama_decode(ctx, batch) != 0) {
                decode_ok = false;
                break;
            }
            pos += chunk;
        }

        if (!decode_ok) {
            llama_memory_clear(mem, true);
            g_state.cached_tokens.clear();
            g_state.cache_valid = false;
            set_error("Failed to evaluate prompt tokens.");
            g_state.generating.store(false);
            callback(nullptr, 0, 1);
            return;
        }

        if (cancelled) {
            // Keep tracked tokens strictly aligned with what was actually evaluated.
            g_state.cached_tokens.assign(prompt_tokens.begin(), prompt_tokens.begin() + pos);
            g_state.cached_n_ctx = n_ctx;
            g_state.cache_valid = (pos > 0);
            const auto end = std::chrono::steady_clock::now();
            const int64_t elapsed_ms =
                std::chrono::duration_cast<std::chrono::milliseconds>(end - start).count();
            {
                std::lock_guard<std::mutex> mlock(g_state.metrics_mutex);
                g_state.last_metrics.generated_tokens = 0;
                g_state.last_metrics.prompt_tokens = pos;
                g_state.last_metrics.reused_tokens = prefix_len;
                g_state.last_metrics.ttft_ms = 0;
                g_state.last_metrics.context_used = pos;
                g_state.last_metrics.context_total = g_state.n_ctx;
                g_state.last_metrics.generation_duration_ms = elapsed_ms;
                g_state.last_metrics.tokens_per_second = 0.0;
            }
            g_state.generating.store(false);
            callback(nullptr, 0, 1);
            return;
        }

        SamplingResult sres = run_sampling_loop(
            model,
            ctx,
            n_prompt,
            prefix_len,
            limit,
            temperature,
            top_p,
            top_k,
            repeat_penalty,
            start,
            callback);

        if (!sres.decode_ok) {
            llama_memory_clear(mem, true);
            g_state.cached_tokens.clear();
            g_state.cache_valid = false;
        } else {
            g_state.cached_tokens.assign(prompt_tokens.begin(), prompt_tokens.end());
            g_state.cached_tokens.insert(
                g_state.cached_tokens.end(),
                sres.decoded_tokens.begin(),
                sres.decoded_tokens.end());
            g_state.cached_n_ctx = n_ctx;
            g_state.cache_valid = true;
        }

        g_state.generating.store(false);
        callback(nullptr, 0, 1);
    });

    return 0;
}

LM_EXPORT int32_t lm_generate_with_image(
    const char* prompt,
    const char* image_path,
    int32_t max_tokens,
    float temperature,
    float top_p,
    int32_t top_k,
    float repeat_penalty,
    lm_token_callback callback) {
    if (prompt == nullptr || image_path == nullptr || callback == nullptr) {
        set_error("Invalid prompt, image path, or callback.");
        return -1;
    }

    std::lock_guard<std::mutex> lock(g_state.mutex);
    if (g_state.model == nullptr || g_state.ctx == nullptr) {
        set_error("No model is currently loaded.");
        return -2;
    }
    if (g_state.mtmd == nullptr || !g_state.has_vision) {
        set_error("Loaded model does not have an active vision runtime (libmtmd).");
        return -3;
    }

    join_worker_locked();
    set_error("");
    g_state.cancel_requested.store(false);
    g_state.generating.store(true);

    std::string prompt_copy(prompt);
    std::string image_copy(image_path);
    const char* marker = mtmd_default_marker();
    if (prompt_copy.find(marker) == std::string::npos) {
        prompt_copy = std::string(marker) + "\n" + prompt_copy;
    }

    llama_model* model = g_state.model;
    llama_context* ctx = g_state.ctx;
    mtmd_context* mctx = g_state.mtmd;
    const int32_t n_batch = g_state.n_batch > 0 ? g_state.n_batch : kDefaultBatchSize;
    const int32_t limit = max_tokens > 0 ? max_tokens : 512;

    g_state.worker = std::thread([=]() {
        const auto start = std::chrono::steady_clock::now();
        LM_LOGI("Starting multimodal generation for image: %s", image_copy.c_str());
        llama_memory_clear(llama_get_memory(ctx), true);
        g_state.cached_tokens.clear();
        g_state.cache_valid = false;

        mtmd_helper_init_opt opt = mtmd_helper_init_opt_default();
        mtmd_helper_bitmap_wrapper bmp_wrap = mtmd_helper_bitmap_init_from_file(
            mctx, image_copy.c_str(), false, opt);
        if (bmp_wrap.bitmap == nullptr) {
            LM_LOGE("Failed to decode image file: %s", image_copy.c_str());
            set_error(std::string("Failed to decode image file: ") + image_copy);
            g_state.generating.store(false);
            callback(nullptr, 0, 1);
            return;
        }
        LM_LOGI("Decoded image %ux%u", mtmd_bitmap_get_nx(bmp_wrap.bitmap), mtmd_bitmap_get_ny(bmp_wrap.bitmap));

        const mtmd_bitmap* bitmaps[1] = { bmp_wrap.bitmap };
        mtmd_input_text inp_text;
        inp_text.text = prompt_copy.c_str();
        inp_text.text_len = prompt_copy.size();
        inp_text.add_special = true;
        inp_text.parse_special = true;

        mtmd_input_chunks* chunks = mtmd_input_chunks_init();
        int32_t tok_rc = mtmd_tokenize(mctx, chunks, &inp_text, bitmaps, 1);
        mtmd_bitmap_free(bmp_wrap.bitmap);

        if (tok_rc != 0) {
            LM_LOGE("mtmd_tokenize failed: %d", tok_rc);
            mtmd_input_chunks_free(chunks);
            set_error("Multimodal tokenization failed (code " + std::to_string(tok_rc) + ").");
            g_state.generating.store(false);
            callback(nullptr, 0, 1);
            return;
        }
        LM_LOGI("mtmd_tokenize succeeded; evaluating chunks...");

        llama_pos new_n_past = 0;
        int32_t eval_rc = mtmd_helper_eval_chunks(
            mctx,
            ctx,
            chunks,
            /* n_past */ 0,
            /* seq_id */ 0,
            /* n_batch */ n_batch,
            /* logits_last */ true,
            &new_n_past);
        mtmd_input_chunks_free(chunks);

        if (eval_rc != 0) {
            LM_LOGE("mtmd_helper_eval_chunks failed: %d", eval_rc);
            set_error("Multimodal image evaluation failed (code " + std::to_string(eval_rc) + ").");
            g_state.generating.store(false);
            callback(nullptr, 0, 1);
            return;
        }
        LM_LOGI("mtmd_helper_eval_chunks succeeded (n_past=%d); sampling...", static_cast<int>(new_n_past));

        run_sampling_loop(
            model,
            ctx,
            static_cast<int32_t>(new_n_past),
            /* reused_tokens */ 0,
            limit,
            temperature,
            top_p,
            top_k,
            repeat_penalty,
            start,
            callback);

        // Always leave KV cache invalid after image turns so the next text turn starts cleanly.
        llama_memory_clear(llama_get_memory(ctx), true);
        g_state.cached_tokens.clear();
        g_state.cache_valid = false;
        g_state.generating.store(false);
        callback(nullptr, 0, 1);
    });

    return 0;
}

LM_EXPORT void lm_cancel(void) {
    g_state.cancel_requested.store(true);
}

LM_EXPORT void lm_get_metrics(lm_metrics* out_metrics) {
    if (out_metrics == nullptr) return;
    std::lock_guard<std::mutex> mlock(g_state.metrics_mutex);
    *out_metrics = g_state.last_metrics;
}

LM_EXPORT const char* lm_last_error(void) {
    std::lock_guard<std::mutex> lock(g_state.error_mutex);
    return g_state.last_error.c_str();
}

LM_EXPORT int32_t lm_count_tokens(const char* text, int32_t add_special) {
    if (text == nullptr) return 0;
    std::lock_guard<std::mutex> lock(g_state.mutex);
    if (g_state.model == nullptr) {
        return -1;
    }
    const llama_vocab* vocab = llama_model_get_vocab(g_state.model);
    const size_t raw_len = std::strlen(text);
    if (raw_len == 0) return 0;
    if (raw_len > static_cast<size_t>(std::numeric_limits<int32_t>::max())) {
        return -2;
    }
    const int32_t len = static_cast<int32_t>(raw_len);
    // Negative return from llama_tokenize with buffer=nullptr gives -needed_tokens.
    int32_t n = llama_tokenize(vocab, text, len, nullptr, 0, add_special != 0, true);
    return n < 0 ? -n : n;
}

}  // extern "C"
