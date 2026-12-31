# Changelog

All notable changes to Kyro are documented in this file.

## Unreleased

### Added
- GitHub Actions CI workflow (`.github/workflows/ci.yml`) running `dart format`, `flutter analyze`, `flutter test`, and host-side C++ prefix tests (`native/tests/prefix_test.cpp`).
- Drift database `schemaVersion = 2` with explicit migration adding 6 query indexes and stronger idempotent `recoverOnStartup()`.
- Path-traversal protection (`GgufParser.isSafeRepoPath`, `ModelStorageService.resolveSafeChildPath`).
- In-memory TTL caching (`5 min`) for Hugging Face search and model details with `forceRefresh`.
- Download duplicate prevention, configurable concurrency (default `2`), bounded exponential backoff retries, and incomplete-stream `Content-Length` checks.
- Split GGUF missing-shard detection and group-level installation gating (`isInstalled` only set when all required files finish).
- Expanded privacy redaction in `AppLogger` (tokens, `Authorization:` headers, private Android/Windows paths).
- New documentation: `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, `docs/ARCHITECTURE.md`, `docs/NATIVE_BUILD.md`, `docs/MODEL_SUPPORT.md`.
- `docs/` tracked in git (verified free of secrets); `design/` remains ignored.

### Changed
- Android `applicationId` and `namespace` updated to `com.kyro.app` (clean install; database filename stays `localmind.sqlite`).
- Native shared library target renamed to `kyro_llama` (`libkyro_llama.so`) with fallback lookup and log tag `KyroNative`.
- Hugging Face `User-Agent` updated to `Kyro-Android/1.0`.
- Unified compatibility engine (`ModelCompatibilityService`) with `deviceFit` and `canLoadNow` modes, exact F16 KV cache metadata formula, and `MemoryInfo.threshold` integration.
- KV cache prefix reuse, chunked prompt decode (`<= n_batch`), `lm_clear_cache()`, `reused_tokens`, and `ttft_ms` metrics in `native/localmind_llama.cpp`.
- Welcome hero updated to `KyroLogo`; GPU toggle hidden (CPU-only build).
