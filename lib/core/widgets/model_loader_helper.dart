import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../providers/app_providers.dart';
import 'error_dialogs.dart';
import 'model_load_sheet.dart';

/// Shared helper to load a model (and its matching `mmproj` projector if installed)
/// off the UI thread while displaying a safe modal progress sheet that can never
/// accidentally pop the GoRouter shell route.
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
  for (final f in modelFiles) {
    if (f.fileType == 'mmproj' || f.filename.toLowerCase().contains('mmproj')) {
      if (await File(f.filePath).exists()) {
        mmprojPath = f.filePath;
        break;
      }
    }
  }

  final settings = await db.getInferenceSettings(modelId: model.id);
  final device = await ref.read(deviceHardwareInfoProvider.future);
  final threads = settings.cpuThreads > 0
      ? settings.cpuThreads
      : device.recommendedThreads;

  if (!context.mounted) return false;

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
                ? 'Loading model + vision projector (${threads}T, ${settings.contextLength ~/ 1024}K ctx)…'
                : 'Loading weights into llama.cpp (${threads}T, ${settings.contextLength ~/ 1024}K ctx)…',
          );
        },
      ).whenComplete(() {
        sheetDismissed = true;
      });

  // Yield one frame so the sheet paints before spawning the loader isolate.
  await Future<void>.delayed(const Duration(milliseconds: 50));

  try {
    await inference.loadModel(
      modelId: model.id,
      modelPath: model.localModelPath,
      mmprojPath: mmprojPath,
      contextLength: settings.contextLength,
      threads: threads,
      gpuLayers: settings.gpuEnabled ? 16 : 0,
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
