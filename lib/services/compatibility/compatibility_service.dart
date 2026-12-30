import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../storage/device_info_service.dart';

enum CompatibilityLevel {
  recommended,
  compatible,
  tight,
  tooLarge,
  unsupported,
}

@immutable
class CompatibilityEstimate {
  const CompatibilityEstimate({
    required this.level,
    required this.estimatedRamBytes,
    required this.kvCacheBytes,
    required this.overheadBytes,
    required this.availableRamBytes,
    required this.totalRequiredStorageBytes,
    required this.availableStorageBytes,
    required this.summary,
    required this.details,
  });

  final CompatibilityLevel level;
  final int estimatedRamBytes;
  final int kvCacheBytes;
  final int overheadBytes;
  final int availableRamBytes;
  final int totalRequiredStorageBytes;
  final int availableStorageBytes;
  final String summary;
  final String details;

  bool get fitsInRam =>
      level == CompatibilityLevel.recommended ||
      level == CompatibilityLevel.compatible ||
      level == CompatibilityLevel.tight;

  bool get hasEnoughStorage =>
      availableStorageBytes <= 0 ||
      totalRequiredStorageBytes <= availableStorageBytes;

  String get badgeLabel => switch (level) {
    CompatibilityLevel.recommended => 'Recommended',
    CompatibilityLevel.compatible => 'Compatible (est.)',
    CompatibilityLevel.tight => 'Tight RAM (est.)',
    CompatibilityLevel.tooLarge => 'Too large (est.)',
    CompatibilityLevel.unsupported => 'Unsupported',
  };
}

/// Estimates per-model and per-quantization memory requirements against
/// available Android RAM. All values are explicitly marked as estimates.
class ModelCompatibilityService {
  const ModelCompatibilityService();

  static const int _baseRuntimeOverheadBytes = 320 * 1024 * 1024; // ~320 MB
  static const int _defaultSafetyMarginBytes = 512 * 1024 * 1024; // ~512 MB

  CompatibilityEstimate evaluate({
    required DeviceHardwareInfo device,
    required int modelBytes,
    int mmprojBytes = 0,
    int contextLength = 4096,
    String architecture = 'unknown',
    bool isVision = false,
  }) {
    if (device.sdkInt > 0 && !device.is64Bit) {
      return CompatibilityEstimate(
        level: CompatibilityLevel.unsupported,
        estimatedRamBytes: modelBytes + mmprojBytes + _baseRuntimeOverheadBytes,
        kvCacheBytes: 0,
        overheadBytes: _baseRuntimeOverheadBytes,
        availableRamBytes: device.availableRamBytes,
        totalRequiredStorageBytes: (modelBytes + mmprojBytes),
        availableStorageBytes: device.availableStorageBytes,
        summary: 'Requires 64-bit CPU (arm64-v8a)',
        details:
            'This device reports ABI ${device.cpuAbi}, which is not supported for large GGUF inference.',
      );
    }

    // Approximate KV cache size scales with context length and model size tier.
    final modelGb = modelBytes / (1024 * 1024 * 1024);
    final kvPer1kTokensMb = math.max(32.0, math.min(256.0, modelGb * 38.0));
    final kvCacheBytes =
        ((contextLength / 1024.0) * kvPer1kTokensMb * 1024 * 1024).round();
    final overheadBytes =
        _baseRuntimeOverheadBytes + (isVision ? 160 * 1024 * 1024 : 0);

    // mmap / weight buffer estimate (~1.05x model bytes + projector + KV + runtime overhead)
    final estimatedRamBytes =
        (modelBytes * 1.05).round() +
        mmprojBytes +
        kvCacheBytes +
        overheadBytes;
    final requiredStorageBytes = modelBytes + mmprojBytes + (128 * 1024 * 1024);

    final availableRam = device.availableRamBytes > 0
        ? device.availableRamBytes
        : (device.totalRamBytes * 0.6).round();

    if (availableRam <= 0) {
      return CompatibilityEstimate(
        level: CompatibilityLevel.compatible,
        estimatedRamBytes: estimatedRamBytes,
        kvCacheBytes: kvCacheBytes,
        overheadBytes: overheadBytes,
        availableRamBytes: 0,
        totalRequiredStorageBytes: requiredStorageBytes,
        availableStorageBytes: device.availableStorageBytes,
        summary: 'Estimate unavailable on this platform',
        details:
            'Android RAM metrics could not be read. Memory usage shown is an estimate based on file size and ${contextLength ~/ 1024}K context.',
      );
    }

    final ratio = estimatedRamBytes / availableRam;
    final usableLimit = availableRam - _defaultSafetyMarginBytes;

    CompatibilityLevel level;
    String summary;
    if (estimatedRamBytes > availableRam || (usableLimit > 0 && ratio > 0.92)) {
      level = CompatibilityLevel.tooLarge;
      summary = 'Likely to exceed available RAM';
    } else if (ratio > 0.75) {
      level = CompatibilityLevel.tight;
      summary = 'May run with reduced context';
    } else if (ratio > 0.45) {
      level = CompatibilityLevel.compatible;
      summary = 'Estimated to fit available RAM';
    } else {
      level = CompatibilityLevel.recommended;
      summary = 'Comfortable fit for this device';
    }

    return CompatibilityEstimate(
      level: level,
      estimatedRamBytes: estimatedRamBytes,
      kvCacheBytes: kvCacheBytes,
      overheadBytes: overheadBytes,
      availableRamBytes: availableRam,
      totalRequiredStorageBytes: requiredStorageBytes,
      availableStorageBytes: device.availableStorageBytes,
      summary: summary,
      details:
          'Estimate for ${contextLength ~/ 1024}K context: weights + projector + KV cache + runtime overhead. Actual usage varies by Android memory pressure.',
    );
  }
}
