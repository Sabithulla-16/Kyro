# LocalMind — Implementation Plan

## Environment Snapshot (Step 0)
- **OS**: Windows (`windows_x64`)
- **Flutter**: `3.41.2` stable (`Dart 3.11.0`)
- **Java**: `17.0.12` LTS
- **Android SDK**: `C:\Users\sabit\AppData\Local\Android\sdk`
- **Android Platforms**: `android-34`, `android-35`, `android-36`
- **Android NDK**: `28.2.13676358`
- **CMake**: `3.22.1`
- **Connected Android devices / AVDs**: None (no emulator images installed, no USB device attached)

## Build Order

1. **Foundation**
   - Create Flutter Android project (`com.localmind.app`).
   - Bundle `Inter` and `JetBrains Mono` fonts + `processor_hero.png` asset.
   - Single Warm Titanium theme layer (`AppColors`, `AppTypography`, `AppSpacing`, `AppTheme` light & dark).
   - Feature-first folders (`presentation`, `domain`, `data`) and separate services (`discovery`, `compatibility`, `download`, `installation`, `storage`, `inference`).
   - GoRouter with 4-tab shell (`Explore`, `Chat`, `Downloads`, `Settings`) and all 17+ routes.
   - Reusable components (`StateView`, `StatusPill`, `ModelCard`, `ConfirmDeleteSheet`, `CompatibilityAlertDialog`, etc.).

2. **Native Spike (`llama.cpp` + C ABI + Dart FFI)**
   - Pin `llama.cpp` to a specific commit and record it in `native/LLAMA_CPP_COMMIT.txt` and `docs/PROGRESS.md`.
   - Write flat C ABI wrapper (`native/localmind_llama.h`, `native/localmind_llama.cpp`) supporting runtime init, model load/unload, context create/free, chat template application from GGUF metadata, token streaming callback, cancellation, performance metrics, and multimodal (`libmtmd`) hooks.
   - Configure Android CMake (`android/app/src/main/cpp/CMakeLists.txt`) targeting `arm64-v8a` with 16 KB page-size linker flag (`-Wl,-z,max-page-size=16384`).
   - Build native `.so` library and link via Dart FFI (`lib/services/inference/ffi_bindings.dart`) using `NativeCallable.listener` + UTF-8 partial-byte buffering.

3. **All 17 Screens + Auxiliary States**
   - Implement every screen's layout, navigation, and states (loading, empty, error, offline, dialogs/sheets) matching the Stitch references and Warm Titanium tokens in both light and dark modes.

4. **Database & Settings (Drift)**
   - Implement all 8 tables from `docs/SPECS.md` §6: `models`, `model_files`, `conversations`, `messages`, `attachments`, `downloads`, `app_settings`, `inference_settings`.
   - Schema versioning, migrations, and repository providers.
   - Secure storage service for optional Hugging Face token.

5. **Discovery (Live Hugging Face API)**
   - Search `/api/models?filter=gguf`, pagination via `Link` header, rate-limit handling.
   - Inspect model details & recursive file tree (`/api/models/{owner}/{repo}/tree/{revision}`).
   - Group split GGUF files, parse quantizations (Q2–Q8, IQ*, F16), detect `mmproj` projectors, extract LFS SHA-256 and commit revision.
   - Compatibility estimator per model/quantization against Android device RAM & storage.

6. **Downloads & Installation**
   - Resumable HTTP Range downloader with revision pinning and `206` validation.
   - Persistent download queue in Drift, pause/resume/cancel/retry.
   - Android background download service / foreground notification with SDK 34+ foreground service types.
   - SHA-256 verification, GGUF header validation, atomic move into permanent model directory, register in Drift.

7. **Inference & Chat**
   - Wire Chat screen, Chat History, Model Selection, and My Models to real Drift + InferenceService.
   - Streaming token display, stop generation, regenerate, copy, share, pin/rename/delete conversations.
   - Safe model switching & automatic unloading.

8. **Vision (`libmtmd`)**
   - Capability-gated vision checks (`mmproj` verification).
   - Image picker & camera with permission handling and attachment review sheet.
   - Multimodal inference wiring and persistent attachment metadata.

9. **Performance, Storage & Diagnostics**
   - Android MethodChannel for real device info (SoC/CPU ABI, total/available RAM, available storage, Android version).
   - Real inference telemetry (tok/s, duration, context utilization) clearly tagged as Measured vs Estimate.
   - Storage category calculator, cleanup actions, delete confirmation with space recovery.
   - Runtime diagnostics screen with sanitized ring-buffer logs.

10. **Release & Verification**
    - Unit tests (GGUF parsing, split files, compatibility estimates, download state machine, UTF-8 buffer, Drift migrations).
    - Widget & integration flow tests.
    - `dart format`, `flutter analyze`, `flutter test`.
    - Build release APK (`flutter build apk --release --target-platform android-arm64`).
    - Write `README.md` with setup, architecture, build instructions, and hardware verification checklist.
