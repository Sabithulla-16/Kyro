import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

@immutable
class DeviceHardwareInfo {
  const DeviceHardwareInfo({
    required this.deviceModel,
    required this.socName,
    required this.cpuAbi,
    required this.supportedAbis,
    required this.cpuCores,
    required this.totalRamBytes,
    required this.availableRamBytes,
    this.lowMemoryThresholdBytes = 0,
    required this.totalStorageBytes,
    required this.availableStorageBytes,
    required this.androidVersion,
    required this.sdkInt,
    required this.lowMemory,
    required this.pageSizeBytes,
  });

  final String deviceModel;
  final String socName;
  final String cpuAbi;
  final List<String> supportedAbis;
  final int cpuCores;
  final int totalRamBytes;
  final int availableRamBytes;
  final int lowMemoryThresholdBytes;
  final int totalStorageBytes;
  final int availableStorageBytes;
  final String androidVersion;
  final int sdkInt;
  final bool lowMemory;
  final int pageSizeBytes;

  bool get isArm64 =>
      cpuAbi.contains('arm64') ||
      supportedAbis.any((a) => a.contains('arm64-v8a'));

  bool get is64Bit =>
      isArm64 ||
      cpuAbi.contains('x86_64') ||
      supportedAbis.any((a) => a.contains('x86_64'));

  int get recommendedThreads {
    if (cpuCores <= 2) return 1;
    if (cpuCores <= 4) return 3;
    return (cpuCores - 2).clamp(2, 6);
  }

  factory DeviceHardwareInfo.fromMap(Map<Object?, Object?> map) {
    final abis =
        (map['supportedAbis'] as List?)
            ?.map((e) => e.toString())
            .toList(growable: false) ??
        const <String>[];
    return DeviceHardwareInfo(
      deviceModel: (map['deviceModel'] as String?) ?? 'Android Device',
      socName: (map['socName'] as String?) ?? 'Unknown SoC',
      cpuAbi:
          (map['cpuAbi'] as String?) ??
          (abis.isNotEmpty ? abis.first : 'unknown'),
      supportedAbis: abis,
      cpuCores:
          (map['cpuCores'] as num?)?.toInt() ?? Platform.numberOfProcessors,
      totalRamBytes: (map['totalRamBytes'] as num?)?.toInt() ?? 0,
      availableRamBytes: (map['availableRamBytes'] as num?)?.toInt() ?? 0,
      lowMemoryThresholdBytes:
          (map['lowMemoryThresholdBytes'] as num?)?.toInt() ?? 0,
      totalStorageBytes: (map['totalStorageBytes'] as num?)?.toInt() ?? 0,
      availableStorageBytes:
          (map['availableStorageBytes'] as num?)?.toInt() ?? 0,
      androidVersion: (map['androidVersion'] as String?) ?? 'Unknown',
      sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 0,
      lowMemory: (map['lowMemory'] as bool?) ?? false,
      pageSizeBytes: (map['pageSizeBytes'] as num?)?.toInt() ?? 4096,
    );
  }

  static DeviceHardwareInfo fallback() {
    return DeviceHardwareInfo(
      deviceModel: Platform.operatingSystem,
      socName: 'Host CPU',
      cpuAbi: Platform.version,
      supportedAbis: const [],
      cpuCores: Platform.numberOfProcessors,
      totalRamBytes: 0,
      availableRamBytes: 0,
      lowMemoryThresholdBytes: 0,
      totalStorageBytes: 0,
      availableStorageBytes: 0,
      androidVersion: Platform.operatingSystemVersion,
      sdkInt: 0,
      lowMemory: false,
      pageSizeBytes: 4096,
    );
  }
}

/// Retrieves real device specs via Android MethodChannel (`com.localmind/device`).
class DeviceInfoService {
  static const MethodChannel _channel = MethodChannel('com.localmind/device');

  Future<DeviceHardwareInfo> getHardwareInfo() async {
    if (!Platform.isAndroid) return DeviceHardwareInfo.fallback();
    try {
      final result = await _channel.invokeMethod<Map<Object?, Object?>>(
        'getDeviceInfo',
      );
      if (result == null) return DeviceHardwareInfo.fallback();
      return DeviceHardwareInfo.fromMap(result);
    } on PlatformException {
      return DeviceHardwareInfo.fallback();
    } on MissingPluginException {
      return DeviceHardwareInfo.fallback();
    }
  }
}
