import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/compatibility/compatibility_service.dart';
import '../../services/discovery/hf_discovery_service.dart';
import '../../services/download/download_manager_service.dart';
import '../../services/inference/inference_service.dart';
import '../../services/installation/model_installation_service.dart';
import '../../services/storage/device_info_service.dart';
import '../../services/storage/model_storage_service.dart';
import '../../services/storage/secure_token_service.dart';
import '../database/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final secureTokenServiceProvider = Provider<SecureTokenService>((ref) {
  return SecureTokenService();
});

final deviceInfoServiceProvider = Provider<DeviceInfoService>((ref) {
  return DeviceInfoService();
});

final modelStorageServiceProvider = Provider<ModelStorageService>((ref) {
  return ModelStorageService();
});

final compatibilityServiceProvider = Provider<ModelCompatibilityService>((ref) {
  return const ModelCompatibilityService();
});

final hfDiscoveryServiceProvider = Provider<HfDiscoveryService>((ref) {
  return HfDiscoveryService(
    tokenService: ref.watch(secureTokenServiceProvider),
  );
});

final modelInstallationServiceProvider = Provider<ModelInstallationService>((
  ref,
) {
  return ModelInstallationService(
    db: ref.watch(databaseProvider),
    storage: ref.watch(modelStorageServiceProvider),
  );
});

final downloadManagerProvider = Provider<ModelDownloadManager>((ref) {
  return ModelDownloadManager(
    db: ref.watch(databaseProvider),
    storage: ref.watch(modelStorageServiceProvider),
    installer: ref.watch(modelInstallationServiceProvider),
    tokenService: ref.watch(secureTokenServiceProvider),
  );
});

final inferenceServiceProvider = Provider<InferenceService>((ref) {
  final service = InferenceService();
  ref.onDispose(service.dispose);
  return service;
});

final deviceHardwareInfoProvider = FutureProvider<DeviceHardwareInfo>((ref) {
  return ref.watch(deviceInfoServiceProvider).getHardwareInfo();
});

final storageBreakdownProvider = FutureProvider<StorageBreakdown>((ref) {
  // Automatically recalculate storage when models, downloads, or chats change.
  ref.watch(installedModelsProvider);
  ref.watch(downloadsStreamProvider.select((s) => s.valueOrNull?.length ?? 0));
  ref.watch(
    downloadsStreamProvider.select(
      (s) => s.valueOrNull?.where((d) => d.status == 'completed').length ?? 0,
    ),
  );
  ref.watch(conversationsProvider);
  return ref.watch(modelStorageServiceProvider).calculateBreakdown();
});

final isOfflineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  final initial = await connectivity.checkConnectivity();
  yield initial.every((r) => r == ConnectivityResult.none);
  await for (final results in connectivity.onConnectivityChanged) {
    yield results.every((r) => r == ConnectivityResult.none);
  }
});

final appSettingsMapProvider = StreamProvider<Map<String, String>>((ref) {
  return ref.watch(databaseProvider).watchAllSettings();
});

final themeModeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(appSettingsMapProvider).valueOrNull ?? const {};
  return switch (settings['theme_mode']) {
    'light' => ThemeMode.light,
    'system' => ThemeMode.system,
    _ => ThemeMode.dark,
  };
});

final installedModelsProvider = StreamProvider<List<Model>>((ref) {
  return ref.watch(databaseProvider).watchInstalledModels();
});

final downloadsStreamProvider = StreamProvider<List<Download>>((ref) {
  return ref.watch(databaseProvider).watchDownloads();
});

final conversationsProvider = StreamProvider<List<Conversation>>((ref) {
  return ref.watch(databaseProvider).watchConversations();
});

final globalInferenceSettingsProvider = StreamProvider<InferenceSetting>((ref) {
  return ref.watch(databaseProvider).watchGlobalInferenceSettings();
});

final activeConversationIdProvider = StateProvider<String?>((ref) => null);
final activeModelIdProvider = StateProvider<String?>((ref) => null);
