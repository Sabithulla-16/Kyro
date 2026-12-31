# Security Policy

## Privacy Architecture
- Kyro runs inference locally on-device via `llama.cpp`. Conversations, prompts, attachments, and model weights never leave the device.
- No account or cloud backend is required.

## Hugging Face Access Tokens
- Tokens are optional (needed only for gated repositories).
- Stored exclusively in Android secure storage (`flutter_secure_storage`).
- Attached **only** to requests targeting `huggingface.co` (never redirect hosts or CDNs).
- Redacted from all diagnostic logs (`AppLogger`).

## File & Download Integrity
- Remote repository filenames and resolved target paths are validated against path traversal (`GgufParser.isSafeRepoPath`, `ModelStorageService.resolveSafeChildPath`).
- Downloads verify HTTP `206` on Range resume, validate `Content-Length` on stream completion, check the 4-byte `GGUF` magic header, and verify LFS SHA-256 checksums when supplied.

## Reporting a Vulnerability
Do not open public issues with sensitive details or credentials. Report security concerns privately via GitHub Security Advisories on `Sabithulla-16/Kyro`.
