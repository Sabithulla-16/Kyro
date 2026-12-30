# LocalMind

**Intelligence. Without limits.** — An offline-first AI assistant for Android built with Flutter, Dart FFI, C++, `llama.cpp`, GGUF models, and SQLite (Drift).

## Architecture

- **State management**: `flutter_riverpod`
- **Navigation**: `go_router` (`StatefulShellRoute.indexedStack` for `Explore`, `Chat`, `Downloads`, `Settings`)
- **Database**: `drift` + `sqlite3_flutter_libs` (`lib/core/database/app_database.dart`, all 8 tables from `docs/SPECS.md` §6)
- **Services** (strictly separated):
  - `lib/services/discovery/` — Live Hugging Face Hub API search, pagination, recursive file tree, split GGUF grouping, `mmproj` pairing
  - `lib/services/compatibility/` — Per-model & per-quantization RAM/storage estimator (always labelled as an estimate)
  - `lib/services/download/` — Resumable HTTP Range downloader with pinned commit revision, `206` check, redirect-safe auth, Android foreground service notifications
  - `lib/services/installation/` — GGUF magic header check, streaming LFS SHA-256 verification, atomic rename, Drift registration
  - `lib/services/storage/` — App-private directory breakdown, safe deletion, Android hardware info MethodChannel, secure HF token storage
  - `lib/services/inference/` — Flat C ABI wrapper (`native/localmind_llama.h`, `.cpp`), `NativeCallable.listener` streaming, UTF-8 partial-byte buffer, GGUF chat template application
- **Design system**: Warm Titanium tokens (`lib/core/theme/`), offline bundled `Inter` and `JetBrains Mono` fonts, full Dark & Light mode support.

## Pinned Native Runtime

`llama.cpp` commit recorded in `native/LLAMA_CPP_COMMIT.txt`:
- Commit: `cf8334daa97a30a5ec5bae9c16469afbf5999e58` (2026-12-29)
- Built via Android NDK `28.2.13676358` + CMake `3.22.1`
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
- Optional Hugging Face access tokens are stored in Android secure storage (`flutter_secure_storage`), attached **only** to `huggingface.co` (never redirect hosts), and redacted from diagnostic logs (`AppLogger`).
- Model files, keystores, and tokens are excluded via `.gitignore`.

## Documentation

- `docs/SPECS.md` — Product specification
- `docs/DECISIONS.md` — Stitch vs. Spec conflict log and engineering decisions
- `docs/SCREEN_MAP.md` — Complete mapping of all 17 primary screens + auxiliary states
- `docs/PLAN.md` — Implementation plan & environment snapshot
- `docs/PROGRESS.md` — Live progress tracker
