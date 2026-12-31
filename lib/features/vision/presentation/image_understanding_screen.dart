import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/system_prompt.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/error_dialogs.dart';
import '../../../core/widgets/model_loader_helper.dart';
import '../../../core/widgets/permission_dialog.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../services/inference/inference_service.dart';
import '../../chat/presentation/widgets/markdown_message.dart';
import 'widgets/attachment_review_sheet.dart';

/// Screen 11 — Image Understanding wired to real `libmtmd` inference with
/// streaming, stop, error handling, attachmentsDir copy, and saving to history.
class ImageUnderstandingScreen extends ConsumerStatefulWidget {
  const ImageUnderstandingScreen({super.key});

  @override
  ConsumerState<ImageUnderstandingScreen> createState() =>
      _ImageUnderstandingScreenState();
}

class _ImageUnderstandingScreenState
    extends ConsumerState<ImageUnderstandingScreen> {
  final _picker = ImagePicker();
  final _uuid = const Uuid();
  final _questionController = TextEditingController(
    text: 'Describe what you see in this image.',
  );

  StreamSubscription<String>? _sub;
  File? _imageFile;
  int _imageBytes = 0;
  bool _analyzing = false;
  bool _stopping = false;
  String _result = '';
  String? _error;

  @override
  void dispose() {
    _sub?.cancel();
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
              'Kyro uses the camera to capture images for private, on-device vision analysis. Photos never leave your device.',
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
      maxWidth: 768,
      maxHeight: 768,
      imageQuality: 85,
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
        _result = '';
        _error = null;
      });
    }
  }

  Future<void> _analyze(Model? visionModel) async {
    if (_analyzing) return;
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
      showAppToast(context, 'Select or capture an image first.');
      return;
    }

    // Acquire in-flight guard before async model loading and DB setup.
    setState(() {
      _analyzing = true;
      _stopping = false;
      _result = '';
      _error = null;
    });

    final ok = await loadModelWithSheet(context, ref, visionModel);
    if (!ok || !mounted) {
      if (mounted) setState(() => _analyzing = false);
      return;
    }

    final inference = ref.read(inferenceServiceProvider);
    if (!inference.hasVision) {
      if (mounted) {
        setState(() {
          _analyzing = false;
          _error =
              'Vision runtime failed to initialize for this projector. Check model files and retry.';
        });
      }
      return;
    }

    final db = ref.read(databaseProvider);
    final storage = ref.read(modelStorageServiceProvider);
    File? persisted;
    final convId = _uuid.v4();
    final msgId = _uuid.v4();
    final now = DateTime.now();
    final question = _questionController.text.trim().isEmpty
        ? 'Describe what you see in this image.'
        : _questionController.text.trim();

    try {
      persisted = await storage.copyAttachmentFile(_imageFile!);
      final persistedFile = persisted;
      final size = await persistedFile.length();
      await db.transaction(() async {
        await db
            .into(db.conversations)
            .insert(
              ConversationsCompanion.insert(
                id: convId,
                title: question.length > 42
                    ? '${question.substring(0, 42)}…'
                    : question,
                activeModelId: Value(visionModel.id),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await db
            .into(db.messages)
            .insert(
              MessagesCompanion.insert(
                id: msgId,
                conversationId: convId,
                role: 'user',
                content: question,
                createdAt: now,
                modelName: Value(visionModel.modelName),
              ),
            );
        await db
            .into(db.attachments)
            .insert(
              AttachmentsCompanion.insert(
                id: _uuid.v4(),
                messageId: msgId,
                filePath: persistedFile.path,
                filename: persistedFile.path.split(Platform.pathSeparator).last,
                mimeType: 'image/jpeg',
                fileSize: Value(size),
              ),
            );
      });
    } catch (e) {
      if (persisted != null) {
        await storage.deleteFiles([persisted.path]);
      }
      if (mounted) {
        setState(() {
          _analyzing = false;
          _error = 'Could not prepare image for analysis: $e';
        });
      }
      return;
    }

    final settings = await db.getInferenceSettings(modelId: visionModel.id);
    final customSys = await db.getSetting(KyroSystemPrompt.settingsKey);
    final systemPrompt = KyroSystemPrompt.build(
      customTemplate: customSys,
      loadedAtDate: inference.loadedAtDate,
      includeVision: true,
    );

    final buf = StringBuffer();
    final start = DateTime.now();

    final effectiveContextLength = inference.loadedContextLength > 0
        ? settings.contextLength.clamp(256, inference.loadedContextLength)
        : settings.contextLength;

    _sub = inference
        .generateStream(
          GenerationRequest(
            messages: [(role: 'user', content: question)],
            conversationId: convId,
            systemPrompt: systemPrompt,
            imagePath: persisted.path,
            contextLength: effectiveContextLength,
            maxTokens: settings.maxTokens,
            temperature: settings.temperature,
            topP: settings.topP,
            topK: settings.topK,
            repetitionPenalty: settings.repetitionPenalty,
          ),
        )
        .listen(
          (chunk) {
            buf.write(chunk);
            if (mounted) setState(() => _result = buf.toString());
          },
          onError: (Object err) async {
            try {
              if (buf.isNotEmpty) {
                await db
                    .into(db.messages)
                    .insert(
                      MessagesCompanion.insert(
                        id: _uuid.v4(),
                        conversationId: convId,
                        role: 'assistant',
                        content: buf.toString().trim(),
                        createdAt: DateTime.now(),
                        generationDurationMs: Value(
                          DateTime.now().difference(start).inMilliseconds,
                        ),
                        modelName: Value(visionModel.modelName),
                      ),
                    );
              }
            } finally {
              if (mounted) {
                setState(() {
                  _analyzing = false;
                  _stopping = false;
                  _error = err.toString().replaceFirst('Exception: ', '');
                });
              }
            }
          },
          onDone: () async {
            String? saveError;
            try {
              final metrics = inference.lastMetrics;
              if (buf.isNotEmpty) {
                await db
                    .into(db.messages)
                    .insert(
                      MessagesCompanion.insert(
                        id: _uuid.v4(),
                        conversationId: convId,
                        role: 'assistant',
                        content: buf.toString().trim(),
                        createdAt: DateTime.now(),
                        generationDurationMs: Value(
                          metrics.generationDurationMs > 0
                              ? metrics.generationDurationMs
                              : DateTime.now().difference(start).inMilliseconds,
                        ),
                        tokenCount: Value(metrics.generatedTokens),
                        modelName: Value(visionModel.modelName),
                      ),
                    );
                ref.read(activeConversationIdProvider.notifier).state = convId;
              }
            } catch (e) {
              saveError = 'Reply could not be saved: $e';
            } finally {
              if (mounted) {
                setState(() {
                  _analyzing = false;
                  _stopping = false;
                  if (saveError != null) _error = saveError;
                });
              }
            }
          },
        );
  }

  void _stop() {
    if (_stopping) return;
    setState(() => _stopping = true);
    ref.read(inferenceServiceProvider).cancelGeneration();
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
                                  ? 'Vision runtime ready'
                                  : 'Missing compatible projector file'),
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
                            : 'Incomplete'),
                  tone: activeVision != null && activeVision.hasVisionProjector
                      ? StatusTone.success
                      : StatusTone.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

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
                            onPressed: _analyzing
                                ? null
                                : () => setState(() {
                                    _imageFile = null;
                                    _imageBytes = 0;
                                    _result = '';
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

          if (_analyzing)
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: p.error),
              onPressed: _stopping ? null : _stop,
              icon: _stopping
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(AppIcons.stop),
              label: Text(_stopping ? 'Stopping…' : 'Stop'),
            )
          else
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

          if (_error != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              _error!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.error),
            ),
          ],

          if (_result.isNotEmpty || _analyzing) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: AppRadii.cardBorder,
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MarkdownMessage(
                    content: _result.isEmpty ? 'Analysing image…' : _result,
                    isStreaming: _analyzing,
                  ),
                  if (!_analyzing && _result.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextButton.icon(
                      onPressed: () => context.go('/chat'),
                      icon: const Icon(AppIcons.chat, size: AppIcons.sm),
                      label: const Text('Continue in Chat'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
