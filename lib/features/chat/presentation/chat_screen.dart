import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/model_loader_helper.dart';
import '../../../core/widgets/permission_dialog.dart';
import '../../../services/inference/inference_service.dart';
import 'widgets/markdown_message.dart';

/// Screen 9 — Chat Interface with:
/// - Real image preview inside sent user message bubbles alongside the question
/// - Inline photo attachment button shown ONLY for vision models
/// - Smooth streaming markdown, code highlighting + copy, and LaTeX math
/// - Merged Send/Stop button & Lucide icons with 48 dp touch targets
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _picker = ImagePicker();
  final _uuid = const Uuid();

  StreamSubscription<String>? _streamSub;
  bool _generating = false;
  bool _stopping = false;
  String _streamingBuffer = '';
  String? _statusError;

  File? _attachedImage;
  String? _attachedImageName;

  @override
  void dispose() {
    _streamSub?.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final duration = AppMotion.of(context, AppMotion.fast);
      final target = _scrollController.position.maxScrollExtent;
      if (duration == Duration.zero) {
        _scrollController.jumpTo(target);
      } else {
        _scrollController.animateTo(
          target,
          duration: duration,
          curve: AppMotion.curve,
        );
      }
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.status;
      if (!status.isGranted) {
        if (!mounted) return;
        final allow = await PermissionDialogs.showExplanation(
          context,
          title: 'Camera access',
          reason:
              'LocalMind uses the camera for private, on-device vision analysis. Photos never leave your device.',
          icon: AppIcons.camera,
        );
        if (!allow) return;
        final req = await Permission.camera.request();
        if (!req.isGranted && mounted) {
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
    if (picked == null || !mounted) return;
    setState(() {
      _attachedImage = File(picked.path);
      _attachedImageName = picked.name;
    });
  }

  Future<void> _showMediaPickerSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(AppIcons.image, size: AppIcons.lg),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(AppIcons.camera, size: AppIcons.lg),
                title: const Text('Take a photo'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendMessage(String text, {Model? activeModel}) async {
    final trimmed = text.trim();
    if ((trimmed.isEmpty && _attachedImage == null) || _generating) return;

    if (activeModel == null) {
      context.push('/chat/select-model');
      return;
    }

    final ok = await loadModelWithSheet(context, ref, activeModel);
    if (!ok || !mounted) return;

    final db = ref.read(databaseProvider);
    var convId = ref.read(activeConversationIdProvider);
    final now = DateTime.now();
    final imageFile = _attachedImage;
    final imageName = _attachedImageName;
    final promptText = trimmed.isEmpty ? 'Describe this image.' : trimmed;

    if (convId == null) {
      convId = _uuid.v4();
      final title = promptText.length > 42
          ? '${promptText.substring(0, 42)}…'
          : promptText;
      await db
          .into(db.conversations)
          .insert(
            ConversationsCompanion.insert(
              id: convId,
              title: title,
              activeModelId: Value(activeModel.id),
              createdAt: now,
              updatedAt: now,
            ),
          );
      ref.read(activeConversationIdProvider.notifier).state = convId;
    }

    // Store clean question text in `messages`; store real image file in `attachments`.
    final userMsgId = _uuid.v4();
    await db
        .into(db.messages)
        .insert(
          MessagesCompanion.insert(
            id: userMsgId,
            conversationId: convId,
            role: 'user',
            content: promptText,
            createdAt: now,
            modelName: Value(activeModel.modelName),
          ),
        );

    if (imageFile != null) {
      final size = await imageFile.length();
      await db
          .into(db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: _uuid.v4(),
              messageId: userMsgId,
              filePath: imageFile.path,
              filename: imageName ?? 'image.jpg',
              mimeType: 'image/jpeg',
              fileSize: Value(size),
            ),
          );
    }

    await (db.update(db.conversations)..where((c) => c.id.equals(convId!)))
        .write(ConversationsCompanion(updatedAt: Value(now)));

    _inputController.clear();
    setState(() {
      _attachedImage = null;
      _attachedImageName = null;
    });
    _scrollToBottom();

    final historyRows =
        await (db.select(db.messages)
              ..where((m) => m.conversationId.equals(convId!))
              ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
            .get();

    final settings = await db.getInferenceSettings(modelId: activeModel.id);
    final req = GenerationRequest(
      messages: [
        for (final r in historyRows) (role: r.role, content: r.content),
      ],
      imagePath: imageFile?.path,
      maxTokens: settings.maxTokens,
      temperature: settings.temperature,
      topP: settings.topP,
      topK: settings.topK,
      repetitionPenalty: settings.repetitionPenalty,
    );

    setState(() {
      _generating = true;
      _stopping = false;
      _streamingBuffer = '';
      _statusError = null;
    });

    final start = DateTime.now();
    final inference = ref.read(inferenceServiceProvider);
    final savedConvId = convId;

    _streamSub = inference
        .generateStream(req)
        .listen(
          (chunk) {
            if (!mounted) return;
            setState(() => _streamingBuffer += chunk);
            _scrollToBottom();
          },
          onError: (Object err) {
            if (!mounted) return;
            setState(() {
              _generating = false;
              _stopping = false;
              _statusError = err.toString();
            });
          },
          onDone: () async {
            final durationMs = DateTime.now().difference(start).inMilliseconds;
            final metrics = inference.lastMetrics;
            if (_streamingBuffer.isNotEmpty) {
              await db
                  .into(db.messages)
                  .insert(
                    MessagesCompanion.insert(
                      id: _uuid.v4(),
                      conversationId: savedConvId,
                      role: 'assistant',
                      content: _streamingBuffer,
                      createdAt: DateTime.now(),
                      generationDurationMs: Value(
                        metrics.generationDurationMs > 0
                            ? metrics.generationDurationMs
                            : durationMs,
                      ),
                      tokenCount: Value(metrics.generatedTokens),
                      modelName: Value(activeModel.modelName),
                    ),
                  );
            }
            if (!mounted) return;
            setState(() {
              _generating = false;
              _stopping = false;
              _streamingBuffer = '';
            });
            _scrollToBottom();
          },
        );
  }

  void _stopGeneration() {
    if (_stopping) return;
    setState(() => _stopping = true);
    ref.read(inferenceServiceProvider).cancelGeneration();
  }

  void _startNewConversation() {
    if (_generating) _stopGeneration();
    ref.read(activeConversationIdProvider.notifier).state = null;
    setState(() {
      _streamingBuffer = '';
      _statusError = null;
      _attachedImage = null;
      _attachedImageName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final modelsAsync = ref.watch(installedModelsProvider);
    final activeId = ref.watch(activeModelIdProvider);
    final convId = ref.watch(activeConversationIdProvider);
    final inference = ref.watch(inferenceServiceProvider);
    final db = ref.watch(databaseProvider);

    final models = modelsAsync.valueOrNull ?? const <Model>[];
    final activeModel = models.isEmpty
        ? null
        : models.firstWhere(
            (m) => m.id == activeId || m.isLoaded,
            orElse: () => models.first,
          );
    final isLoadedNow =
        activeModel != null &&
        inference.isLoaded &&
        inference.loadedModelId == activeModel.id;
    final isVisionModel = activeModel?.modelType == 'vision';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Chat history',
          icon: const Icon(AppIcons.menu, size: AppIcons.lg),
          onPressed: () => context.push('/chat/history'),
        ),
        title: InkWell(
          onTap: () => context.push('/chat/select-model'),
          borderRadius: AppRadii.mdBorder,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  convId == null ? 'New conversation' : 'Local chat',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isLoadedNow
                            ? p.success
                            : (activeModel != null ? p.warning : p.muted),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        activeModel != null
                            ? '${activeModel.modelName} · ${isLoadedNow ? 'Loaded' : 'Tap to load'}'
                            : 'Select a model',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.labelSmall?.copyWith(color: p.muted),
                      ),
                    ),
                    Icon(
                      AppIcons.chevronDown,
                      size: AppIcons.sm,
                      color: p.muted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'New conversation',
            icon: const Icon(AppIcons.newChat, size: AppIcons.lg),
            onPressed: _startNewConversation,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_statusError != null)
            Container(
              width: double.infinity,
              color: p.error.withValues(alpha: 0.12),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
                vertical: AppSpacing.sm,
              ),
              child: Text(
                _statusError!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: p.error),
              ),
            ),

          Expanded(
            child: convId == null
                ? _EmptyChatView(
                    hasModel: activeModel != null,
                    onPromptTap: (prompt) =>
                        _sendMessage(prompt, activeModel: activeModel),
                    onSelectModel: () => context.go('/explore'),
                  )
                : StreamBuilder<List<Message>>(
                    stream: db.watchMessages(convId),
                    builder: (context, snapshot) {
                      final msgs = snapshot.data ?? const <Message>[];
                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(AppSpacing.screen),
                        itemCount: msgs.length + (_generating ? 1 : 0),
                        itemBuilder: (context, i) {
                          if (_generating && i == msgs.length) {
                            return _MessageBubble(
                              role: 'assistant',
                              content: _streamingBuffer,
                              isStreaming: true,
                              isThinking: _streamingBuffer.isEmpty,
                              isStopping: _stopping,
                            );
                          }
                          final msg = msgs[i];
                          return _MessageBubble(
                            messageId: msg.id,
                            db: db,
                            role: msg.role,
                            content: msg.content,
                            modelName: msg.modelName,
                            tokenCount: msg.tokenCount,
                            tokPerSec:
                                msg.generationDurationMs > 0 &&
                                    msg.tokenCount > 0
                                ? (msg.tokenCount * 1000.0) /
                                      msg.generationDurationMs
                                : null,
                            onCopy: () {
                              Clipboard.setData(
                                ClipboardData(text: msg.content),
                              );
                              showAppToast(context, 'Copied');
                            },
                            onShare: () => SharePlus.instance.share(
                              ShareParams(text: msg.content),
                            ),
                            onRegenerate: msg.role == 'assistant' && i > 0
                                ? () => _sendMessage(
                                    msgs[i - 1].content,
                                    activeModel: activeModel,
                                  )
                                : null,
                          );
                        },
                      );
                    },
                  ),
          ),

          // Composer bar
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: p.surface,
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_attachedImage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: p.elevated,
                          borderRadius: AppRadii.mdBorder,
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadii.sm),
                              child: Image.file(
                                _attachedImage!,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 160),
                              child: Text(
                                _attachedImageName ?? 'Image',
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove image',
                              icon: const Icon(
                                AppIcons.close,
                                size: AppIcons.sm,
                              ),
                              onPressed: () => setState(() {
                                _attachedImage = null;
                                _attachedImageName = null;
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      if (isVisionModel)
                        IconButton(
                          tooltip: 'Attach image',
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          icon: Icon(
                            AppIcons.imagePlus,
                            color: p.primary,
                            size: AppIcons.lg,
                          ),
                          onPressed: _generating ? null : _showMediaPickerSheet,
                        ),
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (v) {
                            if (!_generating) {
                              _sendMessage(v, activeModel: activeModel);
                            }
                          },
                          decoration: InputDecoration(
                            hintText: isVisionModel
                                ? 'Ask or attach an image…'
                                : 'Message your local model…',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: _SendStopButton(
                          generating: _generating,
                          stopping: _stopping,
                          onSend: () => _sendMessage(
                            _inputController.text,
                            activeModel: activeModel,
                          ),
                          onStop: _stopGeneration,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChatView extends StatelessWidget {
  const _EmptyChatView({
    required this.hasModel,
    required this.onPromptTap,
    required this.onSelectModel,
  });

  final bool hasModel;
  final ValueChanged<String> onPromptTap;
  final VoidCallback onSelectModel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: p.primarySoft,
              borderRadius: AppRadii.cardBorder,
              border: Border.all(color: p.primary.withValues(alpha: 0.4)),
            ),
            child: Icon(AppIcons.cpu, color: p.primary, size: AppIcons.xl),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'What can I help you with?',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          hasModel
              ? 'Your AI assistant runs locally. Conversations stay on this device.'
              : 'Install a GGUF model first to start chatting offline.',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: p.muted),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (!hasModel)
          FilledButton.icon(
            onPressed: onSelectModel,
            icon: const Icon(AppIcons.explore, size: AppIcons.md),
            label: const Text('Explore models'),
          )
        else
          for (final item in const [
            (AppIcons.lightbulb, 'Explain how neural networks learn.'),
            (AppIcons.code, 'Help me write a clean Dart function.'),
            (AppIcons.fileText, 'Summarise the key ideas of local AI.'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: InkWell(
                onTap: () => onPromptTap(item.$2),
                borderRadius: AppRadii.cardBorder,
                child: Container(
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: AppRadii.cardBorder,
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      Icon(item.$1, size: AppIcons.md, color: p.primary),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          item.$2,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    this.messageId,
    this.db,
    required this.role,
    required this.content,
    this.modelName,
    this.tokenCount = 0,
    this.tokPerSec,
    this.isStreaming = false,
    this.isThinking = false,
    this.isStopping = false,
    this.onCopy,
    this.onShare,
    this.onRegenerate,
  });

  final String? messageId;
  final AppDatabase? db;
  final String role;
  final String content;
  final String? modelName;
  final int tokenCount;
  final double? tokPerSec;
  final bool isStreaming;
  final bool isThinking;
  final bool isStopping;
  final VoidCallback? onCopy;
  final VoidCallback? onShare;
  final VoidCallback? onRegenerate;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isUser = role == 'user';

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md, left: 48),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: p.elevated,
            borderRadius: AppRadii.cardBorder,
            border: Border.all(color: p.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (messageId != null && db != null)
                FutureBuilder<List<Attachment>>(
                  future: db!.getAttachmentsForMessage(messageId!),
                  builder: (context, snap) {
                    final atts = snap.data ?? const <Attachment>[];
                    if (atts.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final a in atts)
                            if (File(a.filePath).existsSync())
                              ClipRRect(
                                borderRadius: AppRadii.mdBorder,
                                child: Image.file(
                                  File(a.filePath),
                                  width: 220,
                                  fit: BoxFit.cover,
                                ),
                              ),
                        ],
                      ),
                    );
                  },
                ),
              Text(content, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.cpu, size: AppIcons.sm, color: p.primary),
              const SizedBox(width: 6),
              Text(
                modelName ?? 'LocalMind',
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: p.secondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isThinking)
            _ThinkingIndicator(stopping: isStopping)
          else
            MarkdownMessage(content: content, isStreaming: isStreaming),
          if (isStopping && !isThinking) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Stopping…',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: p.muted),
            ),
          ],
          if (!isStreaming) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                if (onCopy != null)
                  IconButton(
                    tooltip: 'Copy',
                    icon: Icon(
                      AppIcons.copy,
                      size: AppIcons.sm,
                      color: p.muted,
                    ),
                    onPressed: onCopy,
                  ),
                if (onRegenerate != null)
                  IconButton(
                    tooltip: 'Regenerate',
                    icon: Icon(
                      AppIcons.refresh,
                      size: AppIcons.sm,
                      color: p.muted,
                    ),
                    onPressed: onRegenerate,
                  ),
                if (onShare != null)
                  IconButton(
                    tooltip: 'Share',
                    icon: Icon(
                      AppIcons.share,
                      size: AppIcons.sm,
                      color: p.muted,
                    ),
                    onPressed: onShare,
                  ),
                if (tokenCount > 0) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    tokPerSec != null && tokPerSec! > 0
                        ? '$tokenCount tok · ${tokPerSec!.toStringAsFixed(1)} tok/s'
                        : '$tokenCount tokens',
                    style: AppTypography.mono(
                      context,
                      fontSize: 11,
                      color: p.muted,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Composer Send / Stop button with an active progress ring while generating
/// and a dedicated spinner state while waiting for native cancellation.
class _SendStopButton extends StatelessWidget {
  const _SendStopButton({
    required this.generating,
    required this.stopping,
    required this.onSend,
    required this.onStop,
  });

  final bool generating;
  final bool stopping;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    if (!generating) {
      return IconButton.filled(
        style: IconButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
        ),
        tooltip: 'Send',
        onPressed: onSend,
        icon: const Icon(AppIcons.send, size: AppIcons.md),
      );
    }

    return Semantics(
      button: !stopping,
      label: stopping ? 'Stopping generation' : 'Stop generating',
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: p.error,
              backgroundColor: p.error.withValues(alpha: 0.2),
            ),
          ),
          SizedBox(
            width: 40,
            height: 40,
            child: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: stopping ? p.elevated : p.error,
                foregroundColor: stopping
                    ? p.muted
                    : Theme.of(context).colorScheme.onError,
                padding: EdgeInsets.zero,
              ),
              tooltip: stopping ? 'Stopping…' : 'Stop generating',
              onPressed: stopping ? null : onStop,
              icon: stopping
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: p.primary,
                      ),
                    )
                  : const Icon(AppIcons.stop, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated pulsing dots shown while the model is thinking or encoding an image.
class _ThinkingIndicator extends StatefulWidget {
  const _ThinkingIndicator({this.stopping = false});
  final bool stopping;

  @override
  State<_ThinkingIndicator> createState() => _ThinkingIndicatorState();
}

class _ThinkingIndicatorState extends State<_ThinkingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.stopping ? 'Stopping' : 'Thinking',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: p.secondary),
        ),
        const SizedBox(width: 6),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  Builder(
                    builder: (context) {
                      final phase = (_controller.value * 3 - i) % 3;
                      final active = phase >= 0 && phase < 1.2;
                      final opacity = active ? 1.0 : 0.28;
                      final size = active ? 6.0 : 5.0;
                      return Container(
                        width: size,
                        height: size,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.primary.withValues(alpha: opacity),
                        ),
                      );
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
