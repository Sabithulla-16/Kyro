import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_view.dart';
import '../../../core/widgets/status_pill.dart';

/// Screen 7 — Downloads Manager (persistent queue, resumable progress, storage summary).
class DownloadsManagerScreen extends ConsumerWidget {
  const DownloadsManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final downloadsAsync = ref.watch(downloadsStreamProvider);
    final storageAsync = ref.watch(storageBreakdownProvider);
    final deviceAsync = ref.watch(deviceHardwareInfoProvider);
    final manager = ref.read(downloadManagerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/models'),
            icon: const Icon(AppIcons.layers, size: 18),
            label: const Text('My Models'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        children: [
          // Storage overview card (mirrors Stitch Models & Downloads)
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
                Row(
                  children: [
                    Icon(AppIcons.hardDrive, size: 18, color: p.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Device Storage',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const Spacer(),
                    Text(
                      deviceAsync.valueOrNull != null &&
                              deviceAsync.valueOrNull!.totalStorageBytes > 0
                          ? AppFormatters.bytes(
                              deviceAsync.valueOrNull!.totalStorageBytes,
                            )
                          : '—',
                      style: AppTypography.mono(
                        context,
                        fontSize: 11,
                        color: p.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _MetricMini(
                        label: 'Models',
                        value: AppFormatters.bytes(
                          (storageAsync.valueOrNull?.modelsBytes ?? 0) +
                              (storageAsync.valueOrNull?.projectorsBytes ?? 0),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _MetricMini(
                        label: 'Temp',
                        value: AppFormatters.bytes(
                          storageAsync.valueOrNull?.tempDownloadsBytes ?? 0,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _MetricMini(
                        label: 'Free',
                        value:
                            deviceAsync.valueOrNull != null &&
                                deviceAsync.valueOrNull!.availableStorageBytes >
                                    0
                            ? AppFormatters.bytes(
                                deviceAsync.valueOrNull!.availableStorageBytes,
                              )
                            : '—',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Row(
            children: [
              const Expanded(child: SectionHeader(title: 'DOWNLOAD QUEUE')),
              TextButton(
                onPressed: manager.pauseAll,
                child: const Text('Pause all'),
              ),
              TextButton(
                onPressed: manager.clearCompleted,
                child: const Text('Clear done'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          downloadsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: StateView.loading(title: 'Loading downloads…'),
            ),
            error: (e, _) => StateView.error(
              title: 'Download queue error',
              message: e.toString(),
            ),
            data: (items) {
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: StateView.empty(
                    icon: AppIcons.downloads,
                    title: 'No downloads yet',
                    message:
                        'Browse Hugging Face GGUF models in Explore to start downloading.',
                    actionLabel: 'Explore models',
                    onAction: () => context.go('/explore'),
                  ),
                );
              }

              return ValueListenableBuilder<int>(
                valueListenable: manager.statsTick,
                builder: (context, _, _) {
                  return Column(
                    children: [
                      for (final d in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: _DownloadTile(
                            record: d,
                            speedBps: manager.stats[d.id]?.bytesPerSecond ?? 0,
                            liveDownloaded:
                                manager.stats[d.id]?.downloadedBytes ??
                                d.downloadedBytes,
                            liveTotal:
                                manager.stats[d.id]?.totalBytes ?? d.totalBytes,
                            onPause: () => manager.pause(d.id),
                            onResume: () => manager.startOrResume(d.id),
                            onCancel: () => manager.cancel(d.id),
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MetricMini extends StatelessWidget {
  const _MetricMini({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: p.muted),
        ),
        const SizedBox(height: 2),
        Text(value, style: AppTypography.mono(context, fontSize: 13)),
      ],
    );
  }
}

class _DownloadTile extends StatelessWidget {
  const _DownloadTile({
    required this.record,
    required this.speedBps,
    required this.liveDownloaded,
    required this.liveTotal,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
  });

  final Download record;
  final double speedBps;
  final int liveDownloaded;
  final int liveTotal;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final progress = liveTotal > 0
        ? (liveDownloaded / liveTotal).clamp(0.0, 1.0)
        : 0.0;
    final pct = (progress * 100).round();

    final tone = switch (record.status) {
      'completed' => StatusTone.success,
      'downloading' || 'verifying' || 'installing' => StatusTone.primary,
      'failed' => StatusTone.error,
      'paused' => StatusTone.warning,
      _ => StatusTone.neutral,
    };

    final canPause = record.status == 'downloading';
    final canResume =
        record.status == 'paused' ||
        record.status == 'failed' ||
        record.status == 'queued';
    final canCancel =
        record.status != 'completed' && record.status != 'cancelled';

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.cardBorder,
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  record.modelName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusPill(label: record.status, tone: tone),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            record.filename,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.mono(context, fontSize: 11, color: p.muted),
          ),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
            value: record.status == 'verifying' || record.status == 'installing'
                ? null
                : progress,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${AppFormatters.bytes(liveDownloaded)} / ${AppFormatters.bytes(liveTotal)} ($pct%)'
                  '${speedBps > 0 ? ' · ${AppFormatters.speed(speedBps)} · ${AppFormatters.eta(liveTotal - liveDownloaded, speedBps)}' : ''}',
                  style: AppTypography.mono(
                    context,
                    fontSize: 11,
                    color: p.secondary,
                  ),
                ),
              ),
              if (canPause)
                IconButton(
                  tooltip: 'Pause',
                  icon: const Icon(AppIcons.pause, size: 20),
                  onPressed: onPause,
                ),
              if (canResume)
                IconButton(
                  tooltip: record.status == 'failed' ? 'Retry' : 'Resume',
                  icon: Icon(
                    record.status == 'failed'
                        ? AppIcons.refresh
                        : AppIcons.play,
                    size: 20,
                  ),
                  onPressed: onResume,
                ),
              if (canCancel)
                IconButton(
                  tooltip: 'Cancel',
                  icon: Icon(AppIcons.close, size: 20, color: p.error),
                  onPressed: onCancel,
                ),
            ],
          ),
          if (record.errorMessage != null && record.errorMessage!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                record.errorMessage!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: p.error),
              ),
            ),
        ],
      ),
    );
  }
}
