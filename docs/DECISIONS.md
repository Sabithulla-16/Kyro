# LocalMind — Design & Architecture Decisions

This document records conflicts between the specification (`docs/SPECS.md`), the Stitch project (`Offline AI`, ID `1733108630077738103`), and engineering requirements, along with the chosen resolution.

## 1. Visual vs. Behavioural Conflicts

| # | Area | Stitch Design | Spec / Prompt | Decision |
|---|------|---------------|---------------|----------|
| 1 | App branding | Mixes "Offline AI" (Welcome, Explore, Settings) and "LocalMind" | **LocalMind** (`docs/SPECS.md` §1) | Use **LocalMind** everywhere for consistent branding. |
| 2 | First bottom nav label | "Models" | **Explore**, Chat, Downloads, Settings | Use **Explore** per prompt requirement. |
| 3 | Screens 7 & 8 | Combined into single screen `LocalMind — Models & Downloads` (`4cb040c73e7d4c90a8ea43ab17e96908`) | Screen 7 = Downloads Manager, Screen 8 = My Models | Implement both as distinct routes (`/downloads` and `/models`) reusing the Stitch visual design, with a quick header/tab switch between them so both feel seamless. |
| 4 | Surface palette | `#131313` bg, `#201f1f` surface, `#f3d393` primary, `#d6b77a` primary-container | Spec §13: `#171717` bg, `#202020` surface, `#292929` elevated, `#D6B77A` primary | Use Spec §13 Warm Titanium tokens in a single `AppColors` / `ThemeData` layer for both Dark and Light modes, preserving Stitch's high-contrast pill buttons, subtle borders, and spacing. |
| 5 | Placeholder data | Stitch HTML shows sample models (Llama 3.2, Gemma 2, Qwen 2.5), mock metrics, and static version `v1.4.2 (412)` | No hardcoded catalogue or fake metrics in finished features | Replace all placeholder data with live Hugging Face API data, real SQLite records, real device/storage metrics, and real empty/loading/error states. |
| 6 | Spec file path | Prompt references `docs/SPEC.md` | Repo contains `docs/SPECS.md` | Keep `docs/SPECS.md` untouched and reference it directly. |
| 7 | Runtime & fonts | Stitch HTML loads Google Fonts and Tailwind from CDN | Must work completely offline; native Flutter widgets only | Rebuild everything as native Flutter widgets (no WebView). Bundle `Inter` and `JetBrains Mono` font files as local assets. |

## 2. Technical & Engineering Decisions

| # | Area | Decision | Rationale |
|---|------|----------|-----------|
| 1 | State management | `flutter_riverpod` | Explicit prompt requirement; testable provider graph separating UI, repositories, and services. |
| 2 | Navigation | `go_router` with `StatefulShellRoute.indexedStack` for the 4 bottom tabs | Preserves tab scroll/state across Explore, Chat, Downloads, and Settings while supporting push routes for secondary screens and modal sheets/dialogs. |
| 3 | Local DB | `drift` + `sqlite3_flutter_libs` | Spec §6 schema with typed queries, reactive streams, and explicit `schemaVersion` + migration support. |
| 4 | Networking | `dio` with strict redirect-safe Hugging Face auth interceptor | Token stored in `flutter_secure_storage`, attached **only** when request host is `huggingface.co` (never leaked to CDN/redirect hosts or logs). |
| 5 | Downloads | Resumable HTTP Range downloads + Android background service / notification channel | Persist `revision` commit hash so resumed chunks never mix model versions; verify `206 Partial Content` before appending; validate LFS SHA-256 checksum; atomic rename into final directory. |
| 6 | Native runtime | C++ wrapper exposing a flat C ABI over pinned `llama.cpp` | Compiled via Android NDK (`28.2.13676358`) + CMake (`3.22.1`) targeting `arm64-v8a` first (`x86_64` optional for emulator), linked with 16 KB page alignment (`-Wl,-z,max-page-size=16384`). |
| 7 | Threading & streaming | Background worker thread in C++ / Dart Isolate + `NativeCallable.listener` | Keeps UI responsive at 60/120 fps, handles cancellation safely, buffers partial UTF-8 bytes across token boundaries. |
| 8 | Vision | Capability-gated `libmtmd` + matching `mmproj` file | Never enable image attachment/analysis for text-only models. Validate both model and projector files exist before multimodal load. |
| 9 | Compatibility estimate | Explicit formula: `(modelBytes + mmprojBytes + kvCacheEstimate + runtimeOverhead) vs availableRam` | Always labelled as an **Estimate** per model and quantization. |
| 10 | Missing device note | No physical Android device or AVD emulator attached in this environment | Build & cross-compile full Android APK + native `.so` libraries; run unit & widget tests locally; document exact hardware verification steps in `README.md` and `PROGRESS.md`. |
