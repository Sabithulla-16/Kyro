<div align="center">

<img src="assets/images/kyro_icon.png" alt="Kyro Logo" width="128" height="128" />

# Kyro

**Intelligence. Without limits.**

A fast, private, offline-first AI assistant for Android powered by **llama.cpp**, **GGUF** models, and **libmtmd** on-device vision.

<p>
  <a href="https://github.com/Sabithulla-16/Kyro/releases/tag/v1.0.0">
    <img src="https://img.shields.io/badge/release-v1.0.0-D6B77A?style=for-the-badge" alt="Release v1.0.0" />
  </a>
  <img src="https://img.shields.io/badge/platform-Android%20arm64--v8a-202020?style=for-the-badge&logo=android&logoColor=42A879" alt="Platform Android" />
  <img src="https://img.shields.io/badge/Flutter-3.41.2-202020?style=for-the-badge&logo=flutter&logoColor=719BCB" alt="Flutter 3.41.2" />
  <img src="https://img.shields.io/badge/runtime-llama.cpp%20%2B%20libmtmd-202020?style=for-the-badge" alt="llama.cpp + libmtmd" />
  <img src="https://img.shields.io/badge/privacy-100%25%20offline-42A879?style=for-the-badge" alt="100% Offline" />
</p>

<p>
  <a href="https://github.com/Sabithulla-16/Kyro/releases/download/v1.0.0/Kyro-v1.0.0-arm64.apk">
    <img src="https://img.shields.io/badge/Download%20APK-v1.0.0%20(arm64)-D6B77A?style=for-the-badge&logo=android&logoColor=1B160B" alt="Download APK v1.0.0" />
  </a>
</p>

</div>

---

## About

**Kyro** runs large language and vision models directly on your Android phone with **no cloud inference, no account, and no telemetry**. Discover GGUF models live from Hugging Face, check device RAM compatibility before downloading, download multi-gigabyte models reliably with resume support, and chat completely offline.

### Key Features

- **100% On-Device Inference** — Local CPU inference through a native C++ bridge to `llama.cpp` with streaming tokens, stop/regenerate, KV cache prefix reuse, and chunked prompt evaluation.
- **Vision Understanding** — True pixel-level multimodal chat via `libmtmd` with compatible `mmproj` projector files.
- **Live Hugging Face Discovery** — Search, filter, and browse GGUF repositories with revision pinning, split-shard grouping, missing-shard checks, and compatibility badges.
- **Unified Memory Fit Engine** — Per-model and per-quantization RAM estimates using GGUF KV cache metadata (`deviceFit` and `canLoadNow` modes) against live Android memory metrics.
- **Resilient Downloads** — Persistent HTTP Range resume with `Content-Range` validation, HTTP `416` handling, bounded exponential backoff retries, duplicate prevention, concurrency control, and Android foreground notifications.
- **Safe Installation & Recovery** — GGUF header checks, streaming SHA-256 verification, persisted installation manifests, non-destructive staging/replacement, and idempotent startup recovery.
- **Rich Chat Output** — Offline bundled `Inter` and `JetBrains Mono` fonts, Markdown with syntax-highlighted copyable code blocks, LaTeX math rendering, conversation history, and editable system prompts.
- **Privacy First** — Optional Hugging Face tokens live in Android secure storage, are sent strictly to `huggingface.co` (never redirect hosts), and are redacted from diagnostic logs.

---

## Download

Grab the latest Android APK directly from GitHub Releases:

- **Latest Release (`v1.0.0`):** [Download `Kyro-v1.0.0-arm64.apk`](https://github.com/Sabithulla-16/Kyro/releases/download/v1.0.0/Kyro-v1.0.0-arm64.apk)
- **All Releases:** [github.com/Sabithulla-16/Kyro/releases](https://github.com/Sabithulla-16/Kyro/releases)

| Requirement | Minimum |
| --- | --- |
| OS | Android 8.0+ (API 26+) |
| Architecture | 64-bit `arm64-v8a` |
| Page Size | 16 KB page-size compatible |
| Network | Only needed to search/download models (chat & vision run offline) |

> **Note:** `v1.0.0` uses package ID `com.kyro.app`.

---

## Architecture

Kyro follows a clean, layered architecture with strict separation between UI, state, services, persistence, and native inference:

```text
Flutter UI (Warm Titanium, Riverpod, GoRouter)
  └── Core Providers & DI (lib/core/providers/)
        ├── Discovery Service       (Hugging Face Hub API, TTL cache, GGUF parser)
        ├── Compatibility Service   (Unified RAM & KV cache fit engine)
        ├── Download Manager        (Queue scheduler, HTTP Range/416, retries, FGS)
        ├── Installation Service    (Manifests, SHA-256, staging/backup, split GGUF)
        ├── Storage Service         (App-private dirs, path guard, secure tokens)
        ├── Persistence             (Drift SQLite, schema v3, 9 tables + 7 indexes)
        └── Inference Service       (Dart FFI, NativeCallable.listener, UTF-8 buffer)
              └── libkyro_llama.so  (C++17, llama.cpp + libmtmd, arm64-v8a CPU)
```

---

## Local Setup & Build

### Prerequisites

- **Flutter** `3.41.2` (Dart `^3.11.0`)
- **Java** 17
- **Android SDK** with **NDK `28.2.13676358`** and **CMake `3.22.1`**
- **Git**

### Build Steps

```powershell
# 1. Clone the repository
git clone https://github.com/Sabithulla-16/Kyro.git
cd Kyro

# 2. Clone pinned llama.cpp into native/llama.cpp
git clone https://github.com/ggml-org/llama.cpp.git native/llama.cpp
git -C native/llama.cpp checkout cf8334daa97a30a5ec5bae9c16469afbf5999e58

# 3. Install dependencies & generate Drift code
flutter pub get
dart run build_runner build

# 4. Run formatting, analysis, and tests
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test

# 5. Build the Android ARM64 release APK
flutter build apk --release --target-platform android-arm64
```

The built APK will be located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Details

- **Pinned `llama.cpp` Commit:** `cf8334daa97a30a5ec5bae9c16469afbf5999e58` (`native/LLAMA_CPP_COMMIT.txt`)
- **Native Library:** `libkyro_llama.so` (16 KB aligned with `-Wl,-z,max-page-size=16384`, log tag `KyroNative`)
- **Database:** SQLite via Drift (`schemaVersion = 3`, filename `localmind.sqlite`)
- **Design System:** Warm Titanium (Dark & Light themes), bundled `Inter` & `JetBrains Mono` fonts, Lucide icons
- **CI:** GitHub Actions runs formatting, static analysis, Flutter tests, host-side C++ tests, and Android ARM64 debug build validation

---

<div align="center">
  Built with Flutter, Dart FFI, C++, and llama.cpp.
</div>
