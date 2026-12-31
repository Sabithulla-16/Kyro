import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/services/compatibility/compatibility_service.dart';
import 'package:localmind/services/storage/device_info_service.dart';

void main() {
  const service = ModelCompatibilityService();
  const gb = 1024 * 1024 * 1024;
  const mb = 1024 * 1024;

  DeviceHardwareInfo makeDevice({
    int availableRamGb = 6,
    int totalRamGb = 8,
    int lowMemoryThresholdMb = 256,
    int sdkInt = 35,
    String abi = 'arm64-v8a',
  }) {
    return DeviceHardwareInfo(
      deviceModel: 'Test Phone',
      socName: 'Test SoC',
      cpuAbi: abi,
      supportedAbis: [abi],
      cpuCores: 8,
      totalRamBytes: totalRamGb * gb,
      availableRamBytes: availableRamGb * gb,
      lowMemoryThresholdBytes: lowMemoryThresholdMb * mb,
      totalStorageBytes: 128 * gb,
      availableStorageBytes: 50 * gb,
      androidVersion: '15',
      sdkInt: sdkInt,
      lowMemory: false,
      pageSizeBytes: 16384,
    );
  }

  test(
    'KV cache formula: 28 layers, 8 kvHeads, k=v=128, ctx=4096 = 448 MiB',
    () {
      const kv = GgufKvMetadata(
        layers: 28,
        kvHeads: 8,
        keyLength: 128,
        valueLength: 128,
      );
      expect(kv.computeKvBytes(4096), 448 * mb);
    },
  );

  test(
    'KV cache falls back to embeddingLength / headCount when k/v missing',
    () {
      const kv = GgufKvMetadata(
        layers: 28,
        kvHeads: 8,
        embeddingLength: 4096,
        headCount: 32,
      );
      expect(kv.resolvedKeyLength, 128);
      expect(kv.resolvedValueLength, 128);
      expect(kv.computeKvBytes(4096), 448 * mb);
    },
  );

  test('marks 32-bit device as unsupported', () {
    final est = service.evaluate(
      device: makeDevice(abi: 'armeabi-v7a'),
      modelBytes: 1 * gb,
    );
    expect(est.level, CompatibilityLevel.unsupported);
  });

  test('returns unknown when RAM cannot be read', () {
    final est = service.evaluate(
      device: makeDevice(availableRamGb: 0, totalRamGb: 0),
      modelBytes: 1 * gb,
      mode: CompatibilityMode.deviceFit,
    );
    expect(est.level, CompatibilityLevel.unknown);
    expect(est.badgeLabel, 'Unknown');
  });

  test('small 1.5GB model on 8GB device is recommended (deviceFit)', () {
    final est = service.evaluate(
      device: makeDevice(totalRamGb: 8),
      modelBytes: (1.5 * gb).round(),
      contextLength: 4096,
      mode: CompatibilityMode.deviceFit,
    );
    expect(est.level, CompatibilityLevel.recommended);
    expect(est.fitsInRam, isTrue);
  });

  test('large 8GB model on 8GB device is too large (deviceFit)', () {
    final est = service.evaluate(
      device: makeDevice(totalRamGb: 8),
      modelBytes: 8 * gb,
      contextLength: 4096,
      mode: CompatibilityMode.deviceFit,
    );
    expect(est.level, CompatibilityLevel.tooLarge);
    expect(est.fitsInRam, isFalse);
  });

  test('canLoadNow subtracts lowMemoryThreshold and 256 MiB margin', () {
    final est = service.evaluate(
      device: makeDevice(availableRamGb: 4, lowMemoryThresholdMb: 512),
      modelBytes: 2 * gb,
      contextLength: 4096,
      mode: CompatibilityMode.canLoadNow,
    );
    // 4096 - 512 - 256 = 3328 MiB usable
    expect(est.usableRamBytes, 3328 * mb);
  });

  test('canLoadNow returns tooLarge when usable RAM <= 0', () {
    final est = service.evaluate(
      device: makeDevice(availableRamGb: 0, lowMemoryThresholdMb: 512),
      modelBytes: 1 * gb,
      mode: CompatibilityMode.canLoadNow,
    );
    expect(est.level, CompatibilityLevel.unknown);

    final lowDevice = DeviceHardwareInfo(
      deviceModel: 'Low Phone',
      socName: 'SoC',
      cpuAbi: 'arm64-v8a',
      supportedAbis: const ['arm64-v8a'],
      cpuCores: 4,
      totalRamBytes: 4 * gb,
      availableRamBytes: 400 * mb,
      lowMemoryThresholdBytes: 300 * mb,
      totalStorageBytes: 64 * gb,
      availableStorageBytes: 10 * gb,
      androidVersion: '15',
      sdkInt: 35,
      lowMemory: true,
      pageSizeBytes: 16384,
    );
    final lowEst = service.evaluate(
      device: lowDevice,
      modelBytes: 1 * gb,
      mode: CompatibilityMode.canLoadNow,
    );
    expect(lowEst.level, CompatibilityLevel.tooLarge);
  });

  test('labels size approximate and kv rough when metadata is missing', () {
    final est = service.evaluate(
      device: makeDevice(totalRamGb: 8),
      paramBillions: 3.0,
      contextLength: 4096,
    );
    expect(est.isSizeApproximate, isTrue);
    expect(est.isKvRough, isTrue);
    expect(est.kvEstimateLabel, 'rough');
    expect(est.sizeEstimateLabel, 'approximate');
  });

  test('uses exact kv label when GgufKvMetadata is provided', () {
    final est = service.evaluate(
      device: makeDevice(totalRamGb: 8),
      modelBytes: 2 * gb,
      contextLength: 4096,
      kvMetadata: const GgufKvMetadata(
        layers: 28,
        kvHeads: 8,
        keyLength: 128,
        valueLength: 128,
      ),
    );
    expect(est.isSizeApproximate, isFalse);
    expect(est.isKvRough, isFalse);
    expect(est.kvCacheBytes, 448 * mb);
  });

  test(
    'vision projector adds to estimated RAM and storage (+128MB margin)',
    () {
      final textEst = service.evaluate(
        device: makeDevice(availableRamGb: 6),
        modelBytes: 2 * gb,
      );
      final visionEst = service.evaluate(
        device: makeDevice(availableRamGb: 6),
        modelBytes: 2 * gb,
        mmprojBytes: (0.6 * gb).round(),
        isVision: true,
      );
      expect(
        visionEst.estimatedRamBytes,
        greaterThan(textEst.estimatedRamBytes),
      );
      expect(
        visionEst.totalRequiredStorageBytes,
        greaterThan(textEst.totalRequiredStorageBytes),
      );
      expect(
        ModelCompatibilityService.requiredDownloadStorageBytes(2 * gb),
        2 * gb + 128 * mb,
      );
    },
  );
}
