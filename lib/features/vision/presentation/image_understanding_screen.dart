import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/error_dialogs.dart';
import '../../../core/widgets/permission_dialog.dart';
import '../../../core/widgets/status_pill.dart';
import 'widgets/attachment_review_sheet.dart';

/// Screen 11 — Image Understanding (capability-gated for vision models with mmproj).
class ImageUnderstandingScreen extends ConsumerStatefulWidget {
  const ImageUnderstandingScreen({super.key});

  @override
  ConsumerState<ImageUnderstandingScreen> createState() =>
      _ImageUnderstandingScreenState();
}

class _ImageUnderstandingScreenState
    extends ConsumerState<ImageUnderstandingScreen> {
  final _picker = ImagePicker();
  final _questionController = TextEditingController(
    text: 'Describe what you see in this image.',
  );

  File? _imageFile;
  int _imageBytes = 0;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.status;
      if (!status.isGranted) {
        if (!mounted) return;
        final proceed = await PermissionDialogs.showExplanation(
          context,
          title: 'Camera access',
          reason:
              'LocalMind uses the camera to capture images for private, on-device vision analysis. Photos never leave your device.',
          icon: AppIcons.camera,
        );
        if (!proceed) return;
        final requested = await Permission.camera.request();
        if (!requested.isGranted && mounted) {
          await PermissionDialogs.showDenied(context, permissionName: 'Camera');
          return;
        }
      }
    }

    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      imageQuality: 90,
    );
    if (picked == null) return;
    final file = File(picked.path);
    final size = await file.length();
    if (!mounted) return;

    final accepted = await showAttachmentReviewSheet(
      context,
      file: file,
      sizeBytes: size,
    );
    if (accepted && mounted) {
      setState(() {
        _imageFile = file;
        _imageBytes = size;
      });
    }
  }

  Future<void> _analyze(Model? visionModel) async {
    if (visionModel == null) {
      context.push('/explore/search?category=vision');
      return;
    }
    if (!visionModel.hasVisionProjector) {
      final openDetails = await ErrorDialogs.showMissingProjector(
        context,
        modelName: visionModel.modelName,
      );
      if (openDetails && mounted) {
        final parts = visionModel.repositoryId.split('/');
        if (parts.length == 2) {
          context.push(
            '/explore/model/${Uri.encodeComponent(parts[0])}/${Uri.encodeComponent(parts[1])}',
          );
        }
      }
      return;
    }
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select or capture an image first.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Multimodal libmtmd bridge is ready — load the vision model + mmproj on an Android arm64 device to execute inference.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final models = ref.watch(installedModelsProvider).valueOrNull ?? const [];
    final visionModels = models
        .where((m) => m.modelType == 'vision')
        .toList(growable: false);
    final activeVision = visionModels.isEmpty ? null : visionModels.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Image Understanding')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        children: [
          // Readiness badge
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: AppRadii.cardBorder,
              border: Border.all(color: p.border),
            ),
            child: Row(
              children: [
                Icon(
                  AppIcons.eye,
                  color: activeVision != null && activeVision.hasVisionProjector
                      ? p.success
                      : p.warning,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeVision != null
                            ? activeVision.modelName
                            : 'No vision model installed',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        activeVision == null
                            ? 'Text-only models cannot analyse images.'
                            : (activeVision.hasVisionProjector
                                  ? 'Vision model + mmproj projector ready'
                                  : 'Missing compatible mmproj projector file'),
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: p.muted),
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  label: activeVision == null
                      ? 'Required'
                      : (activeVision.hasVisionProjector
                            ? 'Ready'
                            : 'No mmproj'),
                  tone: activeVision != null && activeVision.hasVisionProjector
                      ? StatusTone.success
                      : StatusTone.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Preview or picker area
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: AppRadii.cardLgBorder,
              border: Border.all(color: p.border),
            ),
            child: _imageFile == null
                ? Column(
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      Icon(AppIcons.imagePlus, size: 40, color: p.muted),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Select an image to analyse locally',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pick(ImageSource.gallery),
                              icon: const Icon(AppIcons.image),
                              label: const Text('Gallery'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _pick(ImageSource.camera),
                              icon: const Icon(AppIcons.camera),
                              label: const Text('Camera'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: AppRadii.mdBorder,
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: Image.file(_imageFile!, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_imageFile!.path.split(Platform.pathSeparator).last} · ${AppFormatters.bytes(_imageBytes)}',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.mono(
                                context,
                                fontSize: 11,
                                color: p.muted,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() {
                              _imageFile = null;
                              _imageBytes = 0;
                            }),
                            child: const Text('Remove'),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Text('Question', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _questionController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Ask something about the image…',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final q in const [
                'Describe this image',
                'Extract visible text',
                'Explain this diagram',
              ])
                ActionChip(
                  label: Text(q),
                  onPressed: () => _questionController.text = q,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton.icon(
            onPressed: () => _analyze(activeVision),
            icon: Icon(
              activeVision == null ? AppIcons.explore : AppIcons.sparkles,
            ),
            label: Text(
              activeVision == null
                  ? 'Find vision models'
                  : 'Analyse image locally',
            ),
          ),
        ],
      ),
    );
  }
}
