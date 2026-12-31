import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../storage/device_info_service.dart';

enum CompatibilityLevel {
  recommended,
  compatible,
  tight,
  tooLarge,
  unsupported,
  unknown,
}

enum CompatibilityMode {
  /// Stable browsing fit label using `0.55 * totalRamBytes`.
  deviceFit,

  /// Immediate load safety check using `availMem - lowMemoryThreshold - 256 MB`.
  canLoadNow,
}

/// Optional GGUF KV cache metadata used for exact F16 KV memory sizing.
@immutable
class GgufKvMetadata {
  const GgufKvMetadata({
    required this.layers,
    required this.kvHeads,
    this.keyLength,
    this.valueLength,
    this.embeddingLength,
    this.headCount,
  });

  final int layers;
  final int kvHeads;
  final int? keyLength;
  final int? valueLength;
  final int? embeddingLength;
  final int? headCount;

  int? get resolvedKeyLength {
    if (keyLength != null && keyLength! > 0) return keyLength;
    if (embeddingLength != null &&
        embeddingLength! > 0 &&
        headCount != null &&
        headCount! > 0) {
      return embeddingLength! ~/ headCount!;
    }
    return null;
  }

  int? get resolvedValueLength {
    if (valueLength != null && valueLength! > 0) return valueLength;
    if (embeddingLength != null &&
        embeddingLength! > 0 &&
        headCount != null &&
        headCount! > 0) {
      return embeddingLength! ~/ headCount!;
    }
    return null;
  }

  /// `kvBytes = contextLength × layers × kvHeads × (keyLength + valueLength) × 2`
  /// where `2` is bytes per element for F16.
  int? computeKvBytes(int contextLength) {
    final k = resolvedKeyLength;
    final v = resolvedValueLength;
    if (layers <= 0 ||
        kvHeads <= 0 ||
        k == null ||
        v == null ||
        contextLength <= 0) {
      return null;
    }
    return contextLength * layers * kvHeads * (k + v) * 2;
  }
}

@immutable
class CompatibilityEstimate {
  const CompatibilityEstimate({
    required this.level,
    required this.mode,
    required this.estimatedRamBytes,
    required this.kvCacheBytes,
    required this.overheadBytes,
    required this.usableRamBytes,
    required this.availableRamBytes,
    required this.totalRequiredStorageBytes,
    required this.availableStorageBytes,
    required this.summary,
    required this.details,
    this.isKvRough = false,
    this.isSizeApproximate = false,
    this.ratio = 0,
  });

  final CompatibilityLevel level;
  final CompatibilityMode mode;
  final int estimatedRamBytes;
  final int kvCacheBytes;
  final int overheadBytes;
  final int usableRamBytes;
  final int availableRamBytes;
  final int totalRequiredStorageBytes;
  final int availableStorageBytes;
  final String summary;
  final String details;
  final bool isKvRough;
  final bool isSizeApproximate;
  final double ratio;

  bool get fitsInRam =>
      level == CompatibilityLevel.recommended ||
      level == CompatibilityLevel.compatible ||
      level == CompatibilityLevel.tight;

  bool get isRecommendedOrCompatible =>
      level == CompatibilityLevel.recommended ||
      level == CompatibilityLevel.compatible;

  bool get hasEnoughStorage =>
      availableStorageBytes <= 0 ||
      totalRequiredStorageBytes <= availableStorageBytes;

  String get kvEstimateLabel => isKvRough ? 'rough' : 'metadata';

  String get sizeEstimateLabel => isSizeApproximate ? 'approximate' : 'exact';

  String get qualifierLabel {
    final tags = <String>[];
    if (isSizeApproximate) tags.add('approximate');
    if (isKvRough) tags.add('rough');
    return tags.isEmpty ? 'est.' : tags.join(', ');
  }

  String get badgeLabel => switch (level) {
    CompatibilityLevel.recommended => 'Recommended',
    CompatibilityLevel.compatible => 'Compatible ($qualifierLabel)',
    CompatibilityLevel.tight => 'Tight ($qualifierLabel)',
    CompatibilityLevel.tooLarge => 'Too large ($qualifierLabel)',
    CompatibilityLevel.unsupported => 'Unsupported',
    CompatibilityLevel.unknown => 'Unknown',
  };
}

/// Single fit engine for Kyro.
///
/// Formula:
/// `required = 1.05 * modelBytes + mmprojBytes + kvBytes + 320 MB (+160 MB vision)`
/// `kvBytes  = contextLength * layers * kvHeads * (keyLength + valueLength) * 2`
///
/// Modes:
/// - [CompatibilityMode.deviceFit]: `usable = 0.55 * totalMem`
/// - [CompatibilityMode.canLoadNow]: `usable = availMem - lowMemoryThreshold - 256 MB`
///
/// Thresholds (provisional until tuned on physical devices):
/// - `usable <= 0` or `ratio > 1.0` -> `tooLarge`
/// - `ratio > 0.85` -> `tight`
/// - `ratio > 0.60` -> `compatible`
/// - otherwise -> `recommended`
class ModelCompatibilityService {
  const ModelCompatibilityService();

  static const int baseRuntimeOverheadBytes = 320 * 1024 * 1024; // 320 MiB
  static const int visionOverheadBytes = 160 * 1024 * 1024; // 160 MiB
  static const int loadSafetyMarginBytes = 256 * 1024 * 1024; // 256 MiB
  static const int storageSafetyMarginBytes = 128 * 1024 * 1024; // 128 MiB
  static const double deviceFitShare = 0.55;
  static const double weightOverheadMultiplier = 1.05;
  static const double approxGbPerBillionParams = 0.62; // Q4_K_M

  /// Required free storage bytes before starting a download.
  static int requiredDownloadStorageBytes(int remainingBytes) =>
      remainingBytes + storageSafetyMarginBytes;

  /// Approximate Q4_K_M model bytes from parameter count (in billions).
  static int approxBytesFromParams(double paramBillions) =>
      (paramBillions * approxGbPerBillionParams * 1024 * 1024 * 1024).round();

  CompatibilityEstimate evaluate({
    required DeviceHardwareInfo device,
    int modelBytes = 0,
    double? paramBillions,
    int mmprojBytes = 0,
    int contextLength = 4096,
    GgufKvMetadata? kvMetadata,
    bool isVision = false,
    CompatibilityMode mode = CompatibilityMode.deviceFit,
  }) {
    final bool isSizeApproximate;
    final int effectiveModelBytes;
    if (modelBytes > 0) {
      effectiveModelBytes = modelBytes;
      isSizeApproximate = false;
    } else if (paramBillions != null && paramBillions > 0) {
      effectiveModelBytes = approxBytesFromParams(paramBillions);
      isSizeApproximate = true;
    } else {
      effectiveModelBytes = 0;
      isSizeApproximate = true;
    }

    final overheadBytes =
        baseRuntimeOverheadBytes + (isVision ? visionOverheadBytes : 0);

    // Compute KV cache from GGUF metadata when available, otherwise rough size-based estimate.
    final exactKv = kvMetadata?.computeKvBytes(contextLength);
    final bool isKvRough;
    final int kvCacheBytes;
    if (exactKv != null) {
      kvCacheBytes = exactKv;
      isKvRough = false;
    } else {
      final modelGb = effectiveModelBytes / (1024 * 1024 * 1024);
      final kvPer1kTokensMb = math.max(32.0, math.min(256.0, modelGb * 38.0));
      kvCacheBytes = ((contextLength / 1024.0) * kvPer1kTokensMb * 1024 * 1024)
          .round();
      isKvRough = true;
    }

    final requiredRamBytes =
        (effectiveModelBytes * weightOverheadMultiplier).round() +
        mmprojBytes +
        kvCacheBytes +
        overheadBytes;
    final requiredStorageBytes = requiredDownloadStorageBytes(
      effectiveModelBytes + mmprojBytes,
    );

    if (device.sdkInt > 0 && !device.is64Bit) {
      return CompatibilityEstimate(
        level: CompatibilityLevel.unsupported,
        mode: mode,
        estimatedRamBytes: requiredRamBytes,
        kvCacheBytes: kvCacheBytes,
        overheadBytes: overheadBytes,
        usableRamBytes: 0,
        availableRamBytes: device.availableRamBytes,
        totalRequiredStorageBytes: requiredStorageBytes,
        availableStorageBytes: device.availableStorageBytes,
        isKvRough: isKvRough,
        isSizeApproximate: isSizeApproximate,
        summary: 'Requires 64-bit CPU (arm64-v8a)',
        details:
            'This device reports ABI ${device.cpuAbi}, which is not supported for GGUF inference.',
      );
    }

    final int usableRamBytes;
    if (mode == CompatibilityMode.canLoadNow) {
      if (device.availableRamBytes <= 0) {
        return _unknownEstimate(
          mode: mode,
          requiredRamBytes: requiredRamBytes,
          kvCacheBytes: kvCacheBytes,
          overheadBytes: overheadBytes,
          availableRamBytes: device.availableRamBytes,
          requiredStorageBytes: requiredStorageBytes,
          availableStorageBytes: device.availableStorageBytes,
          isKvRough: isKvRough,
          isSizeApproximate: isSizeApproximate,
          contextLength: contextLength,
        );
      }
      usableRamBytes =
          device.availableRamBytes -
          device.lowMemoryThresholdBytes -
          loadSafetyMarginBytes;
    } else {
      if (device.totalRamBytes <= 0) {
        return _unknownEstimate(
          mode: mode,
          requiredRamBytes: requiredRamBytes,
          kvCacheBytes: kvCacheBytes,
          overheadBytes: overheadBytes,
          availableRamBytes: device.availableRamBytes,
          requiredStorageBytes: requiredStorageBytes,
          availableStorageBytes: device.availableStorageBytes,
          isKvRough: isKvRough,
          isSizeApproximate: isSizeApproximate,
          contextLength: contextLength,
        );
      }
      usableRamBytes = (device.totalRamBytes * deviceFitShare).round();
    }

    if (usableRamBytes <= 0) {
      return CompatibilityEstimate(
        level: CompatibilityLevel.tooLarge,
        mode: mode,
        estimatedRamBytes: requiredRamBytes,
        kvCacheBytes: kvCacheBytes,
        overheadBytes: overheadBytes,
        usableRamBytes: usableRamBytes,
        availableRamBytes: device.availableRamBytes,
        totalRequiredStorageBytes: requiredStorageBytes,
        availableStorageBytes: device.availableStorageBytes,
        isKvRough: isKvRough,
        isSizeApproximate: isSizeApproximate,
        ratio: double.infinity,
        summary: 'Insufficient usable RAM right now',
        details:
            'Usable memory after Android low-memory threshold and safety margin is exhausted. Close background apps or choose a smaller model/context.',
      );
    }

    final ratio = requiredRamBytes / usableRamBytes;
    final CompatibilityLevel level;
    final String summary;
    if (ratio > 1.0) {
      level = CompatibilityLevel.tooLarge;
      summary = mode == CompatibilityMode.canLoadNow
          ? 'Exceeds currently usable RAM'
          : 'Too large for this device';
    } else if (ratio > 0.85) {
      level = CompatibilityLevel.tight;
      summary = 'Tight fit — may run better with smaller context';
    } else if (ratio > 0.60) {
      level = CompatibilityLevel.compatible;
      summary = 'Estimated to fit this device';
    } else {
      level = CompatibilityLevel.recommended;
      summary = 'Recommended fit for this device';
    }

    final qualifierNote = [
      if (isSizeApproximate) 'size approximate (0.62 GB/B Q4_K_M)',
      if (isKvRough) 'KV cache rough estimate',
    ].join('; ');

    return CompatibilityEstimate(
      level: level,
      mode: mode,
      estimatedRamBytes: requiredRamBytes,
      kvCacheBytes: kvCacheBytes,
      overheadBytes: overheadBytes,
      usableRamBytes: usableRamBytes,
      availableRamBytes: device.availableRamBytes,
      totalRequiredStorageBytes: requiredStorageBytes,
      availableStorageBytes: device.availableStorageBytes,
      isKvRough: isKvRough,
      isSizeApproximate: isSizeApproximate,
      ratio: ratio,
      summary: summary,
      details:
          'Estimate for ${contextLength ~/ 1024}K context (${mode == CompatibilityMode.canLoadNow ? 'current free RAM' : '55% of total RAM'})'
          '${qualifierNote.isNotEmpty ? ': $qualifierNote.' : '.'}',
    );
  }

  CompatibilityEstimate _unknownEstimate({
    required CompatibilityMode mode,
    required int requiredRamBytes,
    required int kvCacheBytes,
    required int overheadBytes,
    required int availableRamBytes,
    required int requiredStorageBytes,
    required int availableStorageBytes,
    required bool isKvRough,
    required bool isSizeApproximate,
    required int contextLength,
  }) {
    return CompatibilityEstimate(
      level: CompatibilityLevel.unknown,
      mode: mode,
      estimatedRamBytes: requiredRamBytes,
      kvCacheBytes: kvCacheBytes,
      overheadBytes: overheadBytes,
      usableRamBytes: 0,
      availableRamBytes: availableRamBytes,
      totalRequiredStorageBytes: requiredStorageBytes,
      availableStorageBytes: availableStorageBytes,
      isKvRough: isKvRough,
      isSizeApproximate: isSizeApproximate,
      summary: 'RAM metrics unavailable',
      details:
          'Could not read Android RAM metrics. Memory usage for ${contextLength ~/ 1024}K context is shown as an estimate only.',
    );
  }
}
