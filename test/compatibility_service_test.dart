import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/services/compatibility/compatibility_service.dart';
import 'package:localmind/services/storage/device_info_service.dart';

void main() {
  const service = ModelCompatibilityService();
  const gb = 1024 * 1024 * 1024;

  DeviceHardwareInfo makeDevice({
    int availableRamGb = 6,
    int totalRamGb = 8,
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
      totalStorageBytes: 128 * gb,
      availableStorageBytes: 50 * gb,
      androidVersion: '15',
      sdkInt: sdkInt,
      lowMemory: false,
      pageSizeBytes: 16384,
    );
  }

  test('marks 32-bit device as unsupported', () {
    final est = service.evaluate(
      device: makeDevice(abi: 'armeabi-v7a'),
      modelBytes: 1 * gb,
    );
    expect(est.level, CompatibilityLevel.unsupported);
  });

  test('small 1.5GB model on 6GB free RAM is recommended', () {
    final est = service.evaluate(
      device: makeDevice(availableRamGb: 6),
      modelBytes: (1.5 * gb).round(),
      contextLength: 4096,
    );
    expect(est.level, CompatibilityLevel.recommended);
    expect(est.fitsInRam, isTrue);
  });

  test('large 8GB model on 4GB free RAM is too large', () {
    final est = service.evaluate(
      device: makeDevice(availableRamGb: 4),
      modelBytes: 8 * gb,
      contextLength: 4096,
    );
    expect(est.level, CompatibilityLevel.tooLarge);
    expect(est.fitsInRam, isFalse);
  });

  test('vision projector adds to estimated RAM and storage', () {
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
    expect(visionEst.estimatedRamBytes, greaterThan(textEst.estimatedRamBytes));
    expect(
      visionEst.totalRequiredStorageBytes,
      greaterThan(textEst.totalRequiredStorageBytes),
    );
  });
}
