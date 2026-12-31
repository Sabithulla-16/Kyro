# Model Support & Compatibility

## GGUF Discovery
Kyro queries Hugging Face Hub live with the `gguf` filter and inspects each repository's recursive file tree at a pinned commit SHA (`revision`).

- **Path safety**: Entries containing `..`, `\`, leading `/`, or null bytes are rejected (`GgufParser.isSafeRepoPath`).
- **Deduplication**: Duplicate paths are removed before grouping.
- **Split GGUF**: Shards matching `-00001-of-0000N.gguf` are grouped as one variant. Incomplete shard sets missing any index are excluded from selectable variants.
- **Projectors (`mmproj`)**: When multiple projector files exist, Kyro prefers projectors in the same directory sharing stem tokens with the model file (and `q8`/`f16` precision when tied). Vision support is only enabled at runtime after `libmtmd` initializes cleanly.

## Compatibility Formula (Provisional Estimates)
All memory labels are **estimates**, not guarantees:

- `required = 1.05 * modelBytes + mmprojBytes + kvBytes + 320 MB (+160 MB vision)`
- `kvBytes = contextLength * layers * kvHeads * (keyLength + valueLength) * 2` (falls back to `embeddingLength / headCount`, or rough size-based estimate labeled `rough`)
- Unknown file size fallback: `0.62 GB` per billion parameters (`Q4_K_M`), labeled `approximate`.
- **Device fit** (browsing): `usable = 0.55 * totalRamBytes`
- **Can load now** (pre-load): `usable = availableRamBytes - lowMemoryThresholdBytes - 256 MB`

Constants (overhead, margins, `0.55` share, and ratio thresholds `0.60 / 0.85 / 1.0`) are provisional until calibrated with on-device measurements across multiple models.
