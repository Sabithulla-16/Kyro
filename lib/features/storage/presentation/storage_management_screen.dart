import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirm_delete_sheet.dart';
import '../../../core/widgets/state_view.dart';

/// Screen 15 — Storage Management (separate categories, space recovery confirmation).
class StorageManagementScreen extends ConsumerWidget {
  const StorageManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final storageAsync = ref.watch(storageBreakdownProvider);
    final deviceAsync = ref.watch(deviceHardwareInfoProvider);
    final storageService = ref.read(modelStorageServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Storage Management'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(AppIcons.refresh),
            onPressed: () {
              ref.invalidate(storageBreakdownProvider);
              ref.invalidate(deviceHardwareInfoProvider);
            },
          ),
        ],
      ),
      body: storageAsync.when(
        loading: () => const StateView.loading(title: 'Scanning storage…'),
        error: (e, _) => StateView.error(
          title: 'Storage scan failed',
          message: e.toString(),
          onAction: () => ref.invalidate(storageBreakdownProvider),
        ),
        data: (b) => ListView(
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
                borderRadius: AppRadii.cardLgBorder,
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LocalMind total',
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: p.muted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppFormatters.bytes(b.totalBytes),
                    style: AppTypography.mono(
                      context,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: p.primary,
                    ),
                  ),
                  if (deviceAsync.valueOrNull != null &&
                      deviceAsync.valueOrNull!.availableStorageBytes > 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Device free space: ${AppFormatters.bytes(deviceAsync.valueOrNull!.availableStorageBytes)}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: p.secondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Container(
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: AppRadii.cardBorder,
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  _StorageRow(
                    icon: AppIcons.layers,
                    title: 'Installed models',
                    bytes: b.modelsBytes,
                    onTap: () => context.go('/models'),
                  ),
                  const Divider(),
                  _StorageRow(
                    icon: AppIcons.eye,
                    title: 'Vision projectors (mmproj)',
                    bytes: b.projectorsBytes,
                  ),
                  const Divider(),
                  _StorageRow(
                    icon: AppIcons.downloads,
                    title: 'Temporary downloads',
                    bytes: b.tempDownloadsBytes,
                  ),
                  const Divider(),
                  _StorageRow(
                    icon: AppIcons.image,
                    title: 'Attachments',
                    bytes: b.attachmentsBytes,
                  ),
                  const Divider(),
                  _StorageRow(
                    icon: AppIcons.hardDrive,
                    title: 'Conversation database',
                    bytes: b.databaseBytes,
                  ),
                  const Divider(),
                  _StorageRow(
                    icon: AppIcons.refresh,
                    title: 'Cache',
                    bytes: b.cacheBytes,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            OutlinedButton.icon(
              onPressed: b.tempDownloadsBytes == 0
                  ? null
                  : () async {
                      final ok = await showConfirmDeleteSheet(
                        context,
                        title: 'Clear temporary downloads?',
                        message:
                            'Incomplete download shards will be removed. Completed models and chats are untouched.',
                        files: [
                          DeleteFileEntry(
                            label: 'downloads/temporary/*',
                            bytes: b.tempDownloadsBytes,
                          ),
                        ],
                        confirmLabel: 'Clear',
                      );
                      if (!ok) return;
                      await storageService.clearTemporaryDownloads();
                      ref.invalidate(storageBreakdownProvider);
                    },
              icon: const Icon(AppIcons.clean),
              label: const Text('Clear temporary downloads'),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: b.cacheBytes == 0
                  ? null
                  : () async {
                      final ok = await showConfirmDeleteSheet(
                        context,
                        title: 'Clear cache?',
                        message:
                            'Clears cached temporary files without deleting conversations or installed models.',
                        files: [
                          DeleteFileEntry(
                            label: 'cache/*',
                            bytes: b.cacheBytes,
                          ),
                        ],
                        confirmLabel: 'Clear cache',
                      );
                      if (!ok) return;
                      await storageService.clearCache();
                      ref.invalidate(storageBreakdownProvider);
                    },
              icon: const Icon(AppIcons.clean),
              label: const Text('Clear cache'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StorageRow extends StatelessWidget {
  const _StorageRow({
    required this.icon,
    required this.title,
    required this.bytes,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final int bytes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListTile(
      leading: Icon(icon, color: p.primary, size: 20),
      title: Text(title, style: Theme.of(context).textTheme.bodyMedium),
      trailing: Text(
        AppFormatters.bytes(bytes),
        style: AppTypography.mono(context, fontSize: 12),
      ),
      onTap: onTap,
    );
  }
}
