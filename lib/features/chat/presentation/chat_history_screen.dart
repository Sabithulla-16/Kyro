import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirm_delete_sheet.dart';
import '../../../core/widgets/state_view.dart';

/// Screen 10 — Chat History (search, pin, rename, delete conversations).
class ChatHistoryScreen extends ConsumerStatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  ConsumerState<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends ConsumerState<ChatHistoryScreen> {
  String _query = '';

  Future<void> _rename(Conversation c) async {
    final controller = TextEditingController(text: c.title);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename conversation'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated == null || updated.isEmpty) return;
    final db = ref.read(databaseProvider);
    await (db.update(db.conversations)..where((t) => t.id.equals(c.id))).write(
      ConversationsCompanion(title: Value(updated)),
    );
  }

  Future<void> _delete(Conversation c) async {
    final db = ref.read(databaseProvider);
    final attachments = await db.getAttachmentsForConversation(c.id);
    if (!mounted) return;
    final ok = await showConfirmDeleteSheet(
      context,
      title: 'Delete conversation?',
      message: 'This permanently removes "${c.title}" and its saved messages.',
      files: [
        for (final a in attachments)
          DeleteFileEntry(label: a.filename, bytes: a.fileSize),
      ],
    );
    if (!ok) return;
    await (db.delete(db.conversations)..where((t) => t.id.equals(c.id))).go();
    if (ref.read(activeConversationIdProvider) == c.id) {
      ref.read(activeConversationIdProvider.notifier).state = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chat History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xs,
              AppSpacing.screen,
              AppSpacing.md,
            ),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search conversations…',
                prefixIcon: Icon(AppIcons.search),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Conversation>>(
              stream: db.watchConversations(query: _query),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const StateView.loading();
                }
                final items = snapshot.data ?? const <Conversation>[];
                if (items.isEmpty) {
                  return const StateView.empty(
                    icon: AppIcons.chat,
                    title: 'No saved conversations',
                    message:
                        'Start a local chat and your conversation history will appear here.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    0,
                    AppSpacing.screen,
                    AppSpacing.xl,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final c = items[i];
                    return InkWell(
                      onTap: () {
                        ref.read(activeConversationIdProvider.notifier).state =
                            c.id;
                        context.pop();
                      },
                      borderRadius: AppRadii.cardBorder,
                      child: Container(
                        padding: AppSpacing.cardPadding,
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: AppRadii.cardBorder,
                          border: Border.all(
                            color: c.isPinned
                                ? p.primary.withValues(alpha: 0.45)
                                : p.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              c.isPinned ? AppIcons.pin : AppIcons.chat,
                              size: 18,
                              color: c.isPinned ? p.primary : p.muted,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppFormatters.relativeDate(c.updatedAt),
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: p.muted),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (v) async {
                                if (v == 'pin') {
                                  await (db.update(
                                    db.conversations,
                                  )..where((t) => t.id.equals(c.id))).write(
                                    ConversationsCompanion(
                                      isPinned: Value(!c.isPinned),
                                    ),
                                  );
                                } else if (v == 'rename') {
                                  await _rename(c);
                                } else if (v == 'delete') {
                                  await _delete(c);
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'pin',
                                  child: Text(c.isPinned ? 'Unpin' : 'Pin'),
                                ),
                                const PopupMenuItem(
                                  value: 'rename',
                                  child: Text('Rename'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
