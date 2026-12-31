# Contributing to Kyro

## Prerequisites
- Flutter `3.41.2` (Dart `^3.11.0`)
- Java 17
- Android NDK `28.2.13676358` & CMake `3.22.1` (for Android builds)
- `g++` with C++17 support (for native host-side tests)

## Workflow
1. Fork or branch from `main`.
2. Keep UI consistent with Warm Titanium (`lib/core/theme/`) and Lucide icons (`lib/core/theme/app_icons.dart`).
3. Do not edit generated `*.g.dart` files manually; run `dart run build_runner build`.
4. Add unit tests alongside behavioral changes.
5. Before opening a PR, run:
   ```bash
   dart format --output=none --set-exit-if-changed lib test
   flutter analyze
   flutter test
   ```
6. Never commit model weights (`*.gguf`), tokens, keystores, or signing credentials.
