import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/compatibility/compatibility_service.dart';
import '../database/app_database.dart';
import '../providers/app_providers.dart';
import '../utils/formatters.dart';
import 'error_dialogs.dart';
import 'model_load_sheet.dart';

/// Shared helper to load a model (and its matching `mmproj` projector if installed)
/// off the UI thread while displaying a safe modal progress sheet that can never
/// accidentally pop the GoRouter shell route.
///
/// Unloads any currently loaded model FIRST when switching, refreshes Android
/// memory metrics, and evaluates `ModelCompatibilityService` in `canLoadNow` mode.
Future<bool> loadModelWithSheet(
  BuildContext context,
  WidgetRef ref,
  Model model,
) async {
  final inference = ref.read(inferenceServiceProvider);
  if (inference.isLoaded && inference.loadedModelId == model.id) {
    ref.read(activeModelIdProvider.notifier).state = model.id;
    return true;
  }

  final file = File(model.localModelPath);
  if (!await file.exists()) {
    if (context.mounted) {
      await ErrorDialogs.showUnsupportedModel(
        context,
        modelName: model.modelName,
        reason: 'Model file is missing on disk. Please re-download it.',
      );
    }
    return false;
  }

  final db = ref.read(databaseProvider);
  final modelFiles = await db.getFilesForModel(model.id);
  String? mmprojPath;
  var mmprojBytes = 0;
  for (final f in modelFiles) {
    if (f.fileType == 'mmproj' || f.filename.toLowerCase().contains('mmproj')) {
      final mmFile = File(f.filePath);
      if (await mmFile.exists()) {
        mmprojPath = f.filePath;
        mmprojBytes = await mmFile.length();
        break;
      }
    }
  }

  // Unload the previous model BEFORE measuring available RAM when switching.
  if (inference.isLoaded && inference.loadedModelId != model.id) {
    inference.unloadModel();
    await db.markModelLoaded(null);
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }

  // Refresh device memory right before loading.
  ref.invalidate(deviceHardwareInfoProvider);
  final device = await ref.read(deviceHardwareInfoProvider.future);
  final settings = await db.getInferenceSettings(modelId: model.id);

  // Sum main model shards (keep projector separate).
  var modelBytes = 0;
  for (final f in modelFiles) {
    final isProjector =
        f.fileType == 'mmproj' || f.filename.toLowerCase().contains('mmproj');
    if (isProjector) continue;
    final shardFile = File(f.filePath);
    if (await shardFile.exists()) {
      modelBytes += await shardFile.length();
    } else if (f.fileSize > 0) {
      modelBytes += f.fileSize;
    }
  }
  if (modelBytes <= 0) {
    modelBytes = await file.length();
  }
  final compat = ref.read(compatibilityServiceProvider);

  var effectiveContextLength = settings.contextLength;
  final estimate = compat.evaluate(
    device: device,
    modelBytes: modelBytes,
    mmprojBytes: mmprojBytes,
    contextLength: effectiveContextLength,
    isVision: mmprojPath != null,
    mode: CompatibilityMode.canLoadNow,
  );

  if (!context.mounted) return false;

  if (estimate.level == CompatibilityLevel.unsupported) {
    await ErrorDialogs.showUnsupportedModel(
      context,
      modelName: model.modelName,
      reason: estimate.summary,
    );
    return false;
  }

  if (estimate.level == CompatibilityLevel.tight) {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tight memory'),
        content: Text(
          '${model.modelName} (${model.quantization}) needs roughly '
          '${AppFormatters.bytes(estimate.estimatedRamBytes)} (${estimate.qualifierLabel}), '
          'while ${AppFormatters.bytes(estimate.usableRamBytes > 0 ? estimate.usableRamBytes : 0)} '
          'is safely usable right now. Continue loading?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Load anyway'),
          ),
        ],
      ),
    );
    if (proceed != true || !context.mounted) return false;
  } else if (estimate.level == CompatibilityLevel.tooLarge) {
    final smallerCtx = effectiveContextLength > 2048
        ? 2048
        : (effectiveContextLength > 1024 ? 1024 : null);
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Model may be too large'),
        content: Text(
          '${model.modelName} (${model.quantization}) needs roughly '
          '${AppFormatters.bytes(estimate.estimatedRamBytes)} (${estimate.qualifierLabel}) '
          'at ${effectiveContextLength ~/ 1024}K context. '
          '${estimate.usableRamBytes > 0 ? 'Only ${AppFormatters.bytes(estimate.usableRamBytes)} is safely usable right now.' : 'Usable RAM is exhausted after Android safety margins.'} '
          'Consider a smaller quantization or closing background apps.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('cancel'),
            child: const Text('Cancel'),
          ),
          if (smallerCtx != null)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('smaller_ctx'),
              child: Text('Use ${smallerCtx ~/ 1024}K ctx'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop('try_anyway'),
            child: const Text('Try anyway'),
          ),
        ],
      ),
    );
    if (action == null || action == 'cancel' || !context.mounted) return false;
    if (action == 'smaller_ctx' && smallerCtx != null) {
      effectiveContextLength = smallerCtx;
    }
  }

  final threads = settings.cpuThreads > 0
      ? settings.cpuThreads
      : device.recommendedThreads;

  BuildContext? sheetContext;
  var sheetDismissed = false;

  void closeSheetSafely() {
    if (sheetDismissed) return;
    sheetDismissed = true;
    final sc = sheetContext;
    if (sc != null && sc.mounted && Navigator.of(sc).canPop()) {
      Navigator.of(sc).pop();
    }
  }

  final sheetFuture =
      showModalBottomSheet<void>(
        context: context,
        isDismissible: false,
        enableDrag: false,
        builder: (ctx) {
          sheetContext = ctx;
          return ModelLoadSheet(
            modelName: model.modelName,
            quantization: model.quantization,
            stage: mmprojPath != null
                ? 'Loading model + vision projector (${threads}T, ${effectiveContextLength ~/ 1024}K ctx)…'
                : 'Loading weights into llama.cpp (${threads}T, ${effectiveContextLength ~/ 1024}K ctx)…',
          );
        },
      ).whenComplete(() {
        sheetDismissed = true;
      });

  // Yield one frame so the sheet paints before spawning the loader isolate.
  await Future<void>.delayed(const Duration(milliseconds: 50));

  try {
    // Only CPU backend is built and tested; keep gpuLayers at 0.
    await inference.loadModel(
      modelId: model.id,
      modelPath: model.localModelPath,
      mmprojPath: mmprojPath,
      contextLength: effectiveContextLength,
      threads: threads,
      gpuLayers: 0,
    );
    ref.read(activeModelIdProvider.notifier).state = model.id;
    await db.markModelLoaded(model.id);
  } catch (e) {
    closeSheetSafely();
    await sheetFuture;
    if (context.mounted) {
      await ErrorDialogs.showUnsupportedModel(
        context,
        modelName: model.modelName,
        reason: e.toString(),
      );
    }
    return false;
  }

  closeSheetSafely();
  await sheetFuture;
  return true;
}
