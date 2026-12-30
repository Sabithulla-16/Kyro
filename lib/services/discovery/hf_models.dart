import 'package:flutter/foundation.dart';

enum ModelKind { text, vision, code }

@immutable
class HfModelSummary {
  const HfModelSummary({
    required this.id,
    required this.owner,
    required this.name,
    required this.modelType,
    required this.downloads,
    required this.likes,
    required this.tags,
    required this.isGated,
    required this.lastModified,
    this.parameterCount = 'Unknown',
    this.libraryName,
  });

  final String id; // e.g. "bartowski/Llama-3.2-3B-Instruct-GGUF"
  final String owner;
  final String name;
  final ModelKind modelType;
  final int downloads;
  final int likes;
  final List<String> tags;
  final bool isGated;
  final DateTime? lastModified;
  final String parameterCount;
  final String? libraryName;

  String get displayName => name
      .replaceAll(RegExp(r'-GGUF$', caseSensitive: false), '')
      .replaceAll('_', ' ')
      .replaceAll('-', ' ');

  factory HfModelSummary.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?) ?? '';
    final parts = id.split('/');
    final owner = parts.length > 1
        ? parts.first
        : (json['author'] as String? ?? 'unknown');
    final name = parts.length > 1 ? parts.sublist(1).join('/') : id;
    final tags =
        (json['tags'] as List?)
            ?.map((e) => e.toString().toLowerCase())
            .toList(growable: false) ??
        const <String>[];

    final isVision =
        tags.any(
          (t) =>
              t.contains('vision') ||
              t.contains('image-text') ||
              t.contains('multimodal') ||
              t.contains('vlm') ||
              t.contains('llava') ||
              t.contains('qwen2-vl') ||
              t.contains('gemma3'),
        ) ||
        name.toLowerCase().contains('vision') ||
        name.toLowerCase().contains('-vl');

    final isCode =
        !isVision &&
        (tags.any((t) => t.contains('code') || t.contains('coder')) ||
            name.toLowerCase().contains('coder') ||
            name.toLowerCase().contains('codellama') ||
            name.toLowerCase().contains('starcoder'));

    final gatedRaw = json['gated'];
    final isGated =
        gatedRaw == true ||
        (gatedRaw is String && gatedRaw.isNotEmpty && gatedRaw != 'false');

    DateTime? lastMod;
    final lmStr = json['lastModified'] as String?;
    if (lmStr != null) lastMod = DateTime.tryParse(lmStr);

    return HfModelSummary(
      id: id,
      owner: owner,
      name: name,
      modelType: isVision
          ? ModelKind.vision
          : (isCode ? ModelKind.code : ModelKind.text),
      downloads: (json['downloads'] as num?)?.toInt() ?? 0,
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      tags: tags,
      isGated: isGated,
      lastModified: lastMod,
      parameterCount: _extractParamCount(name, tags),
      libraryName: json['library_name'] as String?,
    );
  }

  static String _extractParamCount(String name, List<String> tags) {
    final re = RegExp(
      r'(?:^|[^a-zA-Z0-9])(\d+(?:\.\d+)?[bBmM])(?:$|[^a-zA-Z0-9])',
    );
    final match = re.firstMatch(name);
    if (match != null) return match.group(1)!.toUpperCase();
    for (final tag in tags) {
      final m = re.firstMatch(tag);
      if (m != null) return m.group(1)!.toUpperCase();
    }
    return 'Unknown';
  }
}

@immutable
class HfRepoFile {
  const HfRepoFile({required this.path, required this.sizeBytes, this.sha256});

  final String path;
  final int sizeBytes;
  final String? sha256;

  String get filename => path.split('/').last;
  bool get isGguf => filename.toLowerCase().endsWith('.gguf');
  bool get isMmproj => isGguf && filename.toLowerCase().contains('mmproj');
}

@immutable
class ModelVariant {
  const ModelVariant({
    required this.quantization,
    required this.files,
    required this.totalBytes,
    required this.isSplit,
    this.projectorFile,
  });

  final String quantization;
  final List<HfRepoFile>
  files; // Ordered shards for split GGUFs, or single file
  final int totalBytes;
  final bool isSplit;
  final HfRepoFile? projectorFile;

  int get combinedBytes => totalBytes + (projectorFile?.sizeBytes ?? 0);
  String get primaryFilename => files.first.filename;
}

@immutable
class HfModelDetails {
  const HfModelDetails({
    required this.summary,
    required this.revision,
    required this.description,
    required this.licence,
    required this.architecture,
    required this.variants,
    required this.projectors,
  });

  final HfModelSummary summary;
  final String revision; // Exact commit SHA pinned for resumable downloads
  final String description;
  final String licence;
  final String architecture;
  final List<ModelVariant> variants;
  final List<HfRepoFile> projectors;

  bool get hasVisionCapability =>
      projectors.isNotEmpty || summary.modelType == ModelKind.vision;
}

@immutable
class HfSearchPage {
  const HfSearchPage({required this.items, this.nextUrl});

  final List<HfModelSummary> items;
  final String? nextUrl;
  bool get hasMore => nextUrl != null && nextUrl!.isNotEmpty;
}
