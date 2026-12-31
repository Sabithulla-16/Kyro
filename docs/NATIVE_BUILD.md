# Native Build Guide

## Pinned `llama.cpp`
- Repository: `https://github.com/ggml-org/llama.cpp.git`
- Commit: `cf8334daa97a30a5ec5bae9c16469afbf5999e58` (see `native/LLAMA_CPP_COMMIT.txt`)

## Android NDK Build
CMake configuration: `android/app/src/main/cpp/CMakeLists.txt`
- Target library: `kyro_llama` (`libkyro_llama.so`)
- NDK: `28.2.13676358`
- CMake: `3.22.1`
- ABI: `arm64-v8a`
- Page alignment: `-Wl,-z,max-page-size=16384` (Android 15+ 16 KB page support)
- Backend: CPU baseline (`GGML_OPENMP=OFF`, `GGML_LLAMAFILE=OFF`, `GGML_NATIVE=OFF`) + `libmtmd` (`MTMD_VIDEO=OFF`)

```powershell
flutter build apk --release --target-platform android-arm64
```

## Host-Side C++ Tests
Independent helper tests (no Android device required):
```bash
g++ -std=c++17 -Wall -Wextra -Werror native/tests/prefix_test.cpp -o /tmp/prefix_test
/tmp/prefix_test
```
Note: host-side tests verify pure logic (e.g., KV cache prefix calculation) and do **not** validate Android runtime or GPU/NPU behavior.
