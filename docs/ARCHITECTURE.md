# Kyro Architecture

## Layers
- **Presentation** (`lib/features/*/presentation/`): Flutter widgets reading Riverpod providers. UI never calls FFI directly.
- **State & DI** (`lib/core/providers/app_providers.dart`): Wires database, discovery, compatibility, download, installation, storage, and inference services.
- **Services** (`lib/services/`):
  - `discovery`: Hugging Face API client (with 5-min in-memory TTL cache and redirect-safe auth), GGUF parser, split-shard grouping, conservative `mmproj` pairing.
  - `compatibility`: Single fit engine (`ModelCompatibilityService`) supporting `deviceFit` (`0.55 * totalMem`) and `canLoadNow` (`availMem - threshold - 256 MB`).
  - `download`: Persistent `ModelDownloadManager` with HTTP Range resume, duplicate prevention, concurrency cap (default `2`), exponential backoff retries, and Android foreground service notification channel.
  - `installation`: `ModelInstallationService` validating GGUF magic header, SHA-256, safe path containment, atomic move, and split-group completion before marking `isInstalled = true`.
  - `storage`: `ModelStorageService` (app-private layout + `resolveSafeChildPath`), `DeviceInfoService` (`com.localmind/device`), `SecureTokenService`.
  - `inference`: `InferenceService` wrapping `libkyro_llama.so` (`native/localmind_llama.h`, `.cpp`) via `ffi_bindings.dart`, running model loads in `Isolate.run()` and streaming UTF-8 safely via `NativeCallable.listener` + `std::malloc` ownership handoff.
- **Persistence** (`lib/core/database/app_database.dart`): Drift SQLite (`localmind.sqlite`, `schemaVersion = 2`) with 8 tables, foreign keys enabled, 6 query indexes, and idempotent `recoverOnStartup()`.

## Data Flow (Chat)
1. User submits prompt (optional image copied into `attachmentsDir`).
2. `chat_screen.dart` loads settings, clamps `contextLength` to `inference.loadedContextLength`, builds system prompt (`KyroSystemPrompt`), and passes `conversationId`.
3. `InferenceService` clears KV cache on conversation/context/image change, trims history with batch eviction, applies the model's GGUF chat template (merging system role into first user turn if rejected), and streams tokens from C++ worker thread.
4. Partial or completed replies persist to SQLite with token metrics.
