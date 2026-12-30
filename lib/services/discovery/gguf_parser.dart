import 'hf_models.dart';

/// Parses GGUF filenames to extract quantization tiers, group split GGUF
/// shards as a single model variant, and pair `mmproj` projector files.
abstract final class GgufParser {
  static final RegExp _splitPattern = RegExp(
    r'^(.*?)-(\d{5})-of-(\d{5})\.gguf$',
    caseSensitive: false,
  );

  static final RegExp _quantPattern = RegExp(
    r'(IQ\d_[A-Z0-9_]+|Q\d_[A-Z0-9_]+|Q\d_0|Q\d_1|F16|BF16|F32|FP16|MXFP4)',
    caseSensitive: false,
  );

  /// Extracts a normalized quantization label such as `Q4_K_M`, `IQ4_XS`, `F16`.
  static String parseQuantization(String filename) {
    final matches = _quantPattern.allMatches(filename);
    if (matches.isEmpty) return 'UNKNOWN';
    return matches.last.group(1)!.toUpperCase();
  }

  /// Returns true when [filename] is a shard of a split GGUF file.
  static bool isSplitShard(String filename) => _splitPattern.hasMatch(filename);

  /// Returns the base key used to group split shards into a single variant.
  static String splitBaseKey(String filename) {
    final m = _splitPattern.firstMatch(filename);
    if (m != null) return m.group(1)!;
    return filename.replaceAll(RegExp(r'\.gguf$', caseSensitive: false), '');
  }

  /// Builds grouped [ModelVariant] entries from a recursive Hugging Face file tree.
  /// Excludes `mmproj` files from the main variant list and attaches the best
  /// compatible projector when present.
  static ({List<ModelVariant> variants, List<HfRepoFile> projectors})
  buildVariants(List<HfRepoFile> repoFiles) {
    final projectors =
        repoFiles.where((f) => f.isMmproj).toList(growable: false)
          ..sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes));

    final preferredProjector = _pickPreferredProjector(projectors);

    final mainFiles = repoFiles
        .where((f) => f.isGguf && !f.isMmproj)
        .toList(growable: false);

    final grouped = <String, List<HfRepoFile>>{};
    for (final file in mainFiles) {
      final key = splitBaseKey(file.path);
      grouped.putIfAbsent(key, () => []).add(file);
    }

    final variants = <ModelVariant>[];
    for (final entry in grouped.entries) {
      final shards = List<HfRepoFile>.from(entry.value)
        ..sort((a, b) => a.filename.compareTo(b.filename));
      final totalBytes = shards.fold<int>(0, (sum, f) => sum + f.sizeBytes);
      final isSplit = shards.length > 1 || isSplitShard(shards.first.filename);
      final quant = parseQuantization(shards.first.filename);

      variants.add(
        ModelVariant(
          quantization: quant,
          files: shards,
          totalBytes: totalBytes,
          isSplit: isSplit,
          projectorFile: preferredProjector,
        ),
      );
    }

    variants.sort((a, b) => a.totalBytes.compareTo(b.totalBytes));
    return (variants: variants, projectors: projectors);
  }

  static HfRepoFile? _pickPreferredProjector(List<HfRepoFile> projectors) {
    if (projectors.isEmpty) return null;
    for (final p in projectors) {
      if (p.filename.toLowerCase().contains('q8') ||
          p.filename.toLowerCase().contains('f16')) {
        return p;
      }
    }
    return projectors.first;
  }

  /// Parses approximate parameter count in billions (e.g. "3.2B" -> 3.2, "500M" -> 0.5).
  static double? parseParamBillions(String parameterCount) {
    final m = RegExp(
      r'^(\d+(?:\.\d+)?)([BM])$',
      caseSensitive: false,
    ).firstMatch(parameterCount.trim());
    if (m == null) return null;
    final val = double.tryParse(m.group(1)!);
    if (val == null) return null;
    return m.group(2)!.toUpperCase() == 'M' ? val / 1000.0 : val;
  }

  /// Builds the exact Hugging Face download URL using a pinned commit revision.
  static String buildDownloadUrl({
    required String repoId,
    required String revision,
    required String filepath,
  }) {
    final encodedPath = filepath.split('/').map(Uri.encodeComponent).join('/');
    return 'https://huggingface.co/$repoId/resolve/$revision/$encodedPath';
  }
}
