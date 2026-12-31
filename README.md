# Kyro

**Intelligence. Without limits.** — An offline-first AI assistant for Android built with Flutter, Dart FFI, C++, `llama.cpp`, GGUF models, and SQLite (Drift).

## Identity

- **Product name**: Kyro
- **Android application ID / namespace**: `com.kyro.app` *(clean install; database filename remains `localmind.sqlite` for upgrade compatibility)*
- **Native library**: `libkyro_llama.so` (C ABI v2, logging tag `KyroNative`)
- **Dart package name**: `localmind` *(kept to avoid breaking existing imports and Drift generated code)*

## Architecture

- **State management**: `flutter_riverpod`
- **Navigation**: `go_router` (`StatefulShellRoute.indexedStack` for `Explore`, `Chat`, `Downloads`, `Settings`)
- **Database**: `drift` + `sqlite3_flutter_libs` (`lib/core/database/app_database.dart`, `schemaVersion = 2`, 8 tables + 6 indexes)
- **Services**:
  - `lib/services/discovery/` — Live Hugging Face Hub API search, pagination, recursive file tree, in-memory TTL cache, split GGUF grouping, missing-shard detection, conservative `mmproj` pairing
  - `lib/services/compatibility/` — Unified fit engine (`deviceFit` and `canLoadNow`) with GGUF KV cache formula
  - `lib/services/download/` — Resumable HTTP Range downloader with duplicate prevention, configurable concurrency (default `2`), bounded exponential backoff retries, pinned commit revision, `206` verification, and Android foreground service notifications
  - `lib/services/installation/` — GGUF magic header check, streaming LFS SHA-256 verification, atomic rename, safe path containment, split GGUF group completion
  - `lib/services/storage/` — App-private storage breakdown, path-traversal guard (`resolveSafeChildPath`), Android hardware info MethodChannel, secure HF token storage
  - `lib/services/inference/` — Flat C ABI wrapper (`native/localmind_llama.h`, `.cpp`), KV cache prefix reuse, chunked prompt decode (`<= n_batch`), `NativeCallable.listener` streaming, UTF-8 partial-byte buffer, GGUF chat templates
- **Design system**: Warm Titanium tokens (`lib/core/theme/`), offline bundled `Inter` and `JetBrains Mono` fonts, Lucide icons, Dark & Light modes.

## Pinned Native Runtime

`llama.cpp` commit recorded in `native/LLAMA_CPP_COMMIT.txt`:
- Commit: `cf8334daa97a30a5ec5bae9c16469afbf5999e58`
- Android NDK `28.2.13676358`, CMake `3.22.1`, Java 17
- Targets `arm64-v8a` with 16 KB page alignment (`-Wl,-z,max-page-size=16384`)

## Setup & Build

```powershell
# 1. Clone pinned llama.cpp (ignored by git)
git clone https://github.com/ggml-org/llama.cpp.git native/llama.cpp
git -C native/llama.cpp checkout cf8334daa97a30a5ec5bae9c16469afbf5999e58

# 2. Install Dart dependencies & generate Drift code
flutter pub get
dart run build_runner build

# 3. Verify formatting, analysis, and tests
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test

# 4. Build Android arm64 APK
flutter build apk --release --target-platform android-arm64
```

## Security & Privacy

- No account required; no cloud inference API.
- Optional Hugging Face access tokens live in Android secure storage (`flutter_secure_storage`), are sent **only** to `huggingface.co` (never redirect hosts), and are redacted from logs (`AppLogger`).
- Remote filenames and resolved paths are validated against path traversal before writing.
- Model files, keystores, tokens, and `design/` are excluded via `.gitignore`.

## Documentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — Flutter, service, DB, and FFI architecture
- [docs/NATIVE_BUILD.md](docs/NATIVE_BUILD.md) — `llama.cpp` + `libmtmd` NDK build & host tests
- [docs/MODEL_SUPPORT.md](docs/MODEL_SUPPORT.md) — GGUF parsing, split shards, vision projectors, and compatibility estimates
- [SECURITY.md](SECURITY.md) — Security model & vulnerability reporting
- [CONTRIBUTING.md](CONTRIBUTING.md) — Development workflow & CI checks
- [CHANGELOG.md](CHANGELOG.md) — Release and engineering history
- [docs/SPECS.md](docs/SPECS.md) — Product specification
- [docs/DECISIONS.md](docs/DECISIONS.md) — Design & engineering decisions
- [docs/SCREEN_MAP.md](docs/SCREEN_MAP.md) — Complete screen map
- [docs/PLAN.md](docs/PLAN.md) — Implementation plan
- [docs/PROGRESS.md](docs/PROGRESS.md) — Progress tracker
