import 'hf_models.dart';

/// Parses GGUF filenames to extract quantization tiers, group split GGUF
/// shards as a single model variant, detect missing shards, and pair `mmproj`
/// projector files conservatively.
abstract final class GgufParser {
  static final RegExp _splitPattern = RegExp(
    r'^(.*?)-(\d{5})-of-(\d{5})\.gguf$',
    caseSensitive: false,
  );

  static final RegExp _quantPattern = RegExp(
    r'(IQ\d_[A-Z0-9_]+|Q\d_[A-Z0-9_]+|Q\d_0|Q\d_1|F16|BF16|F32|FP16|MXFP4)',
    caseSensitive: false,
  );

  /// Returns true when [path] contains no path-traversal segments or illegal characters.
  static bool isSafeRepoPath(String path) {
    if (path.isEmpty || path.contains('\u0000')) return false;
    if (path.startsWith('/') || path.startsWith('\\')) return false;
    if (path.contains('\\')) return false;
    final segments = path.split('/');
    for (final seg in segments) {
      if (seg.isEmpty || seg == '.' || seg == '..') return false;
    }
    return true;
  }

  /// Extracts a normalized quantization label such as `Q4_K_M`, `IQ4_XS`, `F16`.
  static String parseQuantization(String filename) {
    final matches = _quantPattern.allMatches(filename);
    if (matches.isEmpty) return 'UNKNOWN';
    return matches.last.group(1)!.toUpperCase();
  }

  /// Returns true when [filename] is a shard of a split GGUF file.
  static bool isSplitShard(String filename) => _splitPattern.hasMatch(filename);

  /// Returns `(shardIndex, shardTotal)` (1-based) when [filename] matches split GGUF syntax.
  static ({int index, int total})? parseSplitShardInfo(String filename) {
    final m = _splitPattern.firstMatch(filename);
    if (m == null) return null;
    final idx = int.tryParse(m.group(2)!);
    final total = int.tryParse(m.group(3)!);
    if (idx == null || total == null || idx < 1 || total < 1 || idx > total) {
      return null;
    }
    return (index: idx, total: total);
  }

  /// Returns missing 1-based shard indices for a grouped split GGUF variant.
  static List<int> findMissingShards(List<HfRepoFile> shards) {
    final present = <int>{};
    int? expectedTotal;
    for (final f in shards) {
      final info = parseSplitShardInfo(f.filename);
      if (info == null) continue;
      present.add(info.index);
      expectedTotal ??= info.total;
    }
    if (expectedTotal == null) return const [];
    final missing = <int>[];
    for (var i = 1; i <= expectedTotal; i++) {
      if (!present.contains(i)) missing.add(i);
    }
    return missing;
  }

  /// Returns the base key used to group split shards into a single variant.
  static String splitBaseKey(String filename) {
    final m = _splitPattern.firstMatch(filename);
    if (m != null) return m.group(1)!;
    return filename.replaceAll(RegExp(r'\.gguf$', caseSensitive: false), '');
  }

  /// Builds grouped [ModelVariant] entries from a recursive Hugging Face file tree.
  /// - Deduplicates duplicate paths.
  /// - Ignores unsafe path-traversal entries.
  /// - Excludes incomplete split GGUF variants missing required shards.
  /// - Attaches `mmproj` projector files using conservative directory/name matching.
  static ({List<ModelVariant> variants, List<HfRepoFile> projectors})
  buildVariants(List<HfRepoFile> repoFiles) {
    final seenPaths = <String>{};
    final uniqueSafeFiles = <HfRepoFile>[];
    for (final f in repoFiles) {
      if (!isSafeRepoPath(f.path)) continue;
      if (seenPaths.add(f.path.toLowerCase())) {
        uniqueSafeFiles.add(f);
      }
    }

    final projectors =
        uniqueSafeFiles.where((f) => f.isMmproj).toList(growable: false)
          ..sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes));

    final mainFiles = uniqueSafeFiles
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
      final isSplit = shards.length > 1 || isSplitShard(shards.first.filename);
      if (isSplit && findMissingShards(shards).isNotEmpty) {
        // Skip incomplete split GGUF sets missing one or more shards.
        continue;
      }

      final totalBytes = shards.fold<int>(0, (sum, f) => sum + f.sizeBytes);
      final quant = parseQuantization(shards.first.filename);
      final matchedProjector = _pickCompatibleProjector(
        shards.first,
        projectors,
      );

      variants.add(
        ModelVariant(
          quantization: quant,
          files: shards,
          totalBytes: totalBytes,
          isSplit: isSplit,
          projectorFile: matchedProjector,
        ),
      );
    }

    variants.sort((a, b) => a.totalBytes.compareTo(b.totalBytes));
    return (variants: variants, projectors: projectors);
  }

  /// Associates a projector with a model variant conservatively:
  /// 1. Prefer projectors in the same directory as the model file.
  /// 2. Prefer projectors sharing the model stem/family tokens when multiple exist.
  /// 3. Among candidates, prefer `q8` or `f16` precision for stability.
  static HfRepoFile? _pickCompatibleProjector(
    HfRepoFile modelFile,
    List<HfRepoFile> projectors,
  ) {
    if (projectors.isEmpty) return null;
    if (projectors.length == 1) return projectors.first;

    final modelDir = modelFile.path.contains('/')
        ? modelFile.path.substring(0, modelFile.path.lastIndexOf('/'))
        : '';
    final sameDir = projectors.where((p) {
      final pDir = p.path.contains('/')
          ? p.path.substring(0, p.path.lastIndexOf('/'))
          : '';
      return pDir == modelDir;
    }).toList();

    final pool = sameDir.isNotEmpty ? sameDir : projectors;
    final stemTokens = splitBaseKey(modelFile.filename)
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((t) => t.length >= 3)
        .toSet();

    HfRepoFile? best;
    var bestScore = -1;
    for (final proj in pool) {
      final lower = proj.filename.toLowerCase();
      var score = 0;
      for (final tok in stemTokens) {
        if (lower.contains(tok)) score += 2;
      }
      if (lower.contains('q8') || lower.contains('f16')) score += 1;
      if (score > bestScore) {
        bestScore = score;
        best = proj;
      }
    }
    return best ?? pool.first;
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
    if (!isSafeRepoPath(filepath)) {
      throw ArgumentError.value(filepath, 'filepath', 'Unsafe repository path');
    }
    final encodedPath = filepath.split('/').map(Uri.encodeComponent).join('/');
    return 'https://huggingface.co/$repoId/resolve/$revision/$encodedPath';
  }
}
