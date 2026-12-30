import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../services/inference/inference_service.dart';

/// Screen 13 — Device Performance (clearly distinguishes Measured vs Estimate).
class DevicePerformanceScreen extends ConsumerWidget {
  const DevicePerformanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final deviceAsync = ref.watch(deviceHardwareInfoProvider);
    final inference = ref.watch(inferenceServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Performance'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(AppIcons.refresh),
            onPressed: () => ref.invalidate(deviceHardwareInfoProvider),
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
          ValueListenableBuilder<InferenceMetrics>(
            valueListenable: inference.metricsNotifier,
            builder: (context, metrics, _) {
              return Container(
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
                        Text(
                          'Inference Telemetry',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const Spacer(),
                        StatusPill(
                          label: inference.isLoaded ? 'Loaded' : 'Idle',
                          tone: inference.isLoaded
                              ? StatusTone.success
                              : StatusTone.neutral,
                          showDot: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _PerfStat(
                            label: 'Speed (measured)',
                            value: metrics.tokensPerSecond > 0
                                ? '${metrics.tokensPerSecond.toStringAsFixed(1)} tok/s'
                                : '—',
                          ),
                        ),
                        Expanded(
                          child: _PerfStat(
                            label: 'Last duration',
                            value: metrics.generationDurationMs > 0
                                ? AppFormatters.duration(
                                    Duration(
                                      milliseconds:
                                          metrics.generationDurationMs,
                                    ),
                                  )
                                : '—',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Context utilisation: ${metrics.contextUsed} / ${metrics.contextTotal > 0 ? metrics.contextTotal : '—'} tokens',
                      style: AppTypography.mono(
                        context,
                        fontSize: 11,
                        color: p.muted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    LinearProgressIndicator(value: metrics.contextUtilization),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),

          deviceAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Hardware info error: $e'),
            data: (d) {
              final usedRam = d.totalRamBytes > d.availableRamBytes
                  ? d.totalRamBytes - d.availableRamBytes
                  : 0;
              final ramRatio = d.totalRamBytes > 0
                  ? (usedRam / d.totalRamBytes).clamp(0.0, 1.0)
                  : 0.0;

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
                        Text(
                          'Device Hardware',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const Spacer(),
                        const StatusPill(
                          label: 'Android API',
                          tone: StatusTone.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _RowKV(label: 'Device', value: d.deviceModel),
                    const Divider(height: AppSpacing.lg),
                    _RowKV(label: 'SoC', value: d.socName),
                    const Divider(height: AppSpacing.lg),
                    _RowKV(label: 'CPU ABI', value: d.cpuAbi),
                    const Divider(height: AppSpacing.lg),
                    _RowKV(
                      label: 'CPU cores',
                      value: '${d.cpuCores} (rec. ${d.recommendedThreads}T)',
                    ),
                    const Divider(height: AppSpacing.lg),
                    _RowKV(
                      label: 'Page size',
                      value: '${d.pageSizeBytes ~/ 1024} KB',
                    ),
                    const Divider(height: AppSpacing.lg),
                    Text(
                      'RAM usage (est.): ${AppFormatters.bytes(usedRam)} / ${AppFormatters.bytes(d.totalRamBytes)}',
                      style: AppTypography.mono(
                        context,
                        fontSize: 11,
                        color: p.secondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    LinearProgressIndicator(value: ramRatio),
                    if (d.lowMemory) ...[
                      const SizedBox(height: AppSpacing.md),
                      const StatusPill(
                        label: 'Android reports low memory pressure',
                        tone: StatusTone.warning,
                        icon: AppIcons.warning,
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Note: Android restricts unrestricted CPU/GPU utilisation counters on most devices. Memory pressure values are OS-reported estimates.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.muted),
          ),
        ],
      ),
    );
  }
}

class _PerfStat extends StatelessWidget {
  const _PerfStat({required this.label, required this.value});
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
        const SizedBox(height: 4),
        Text(value, style: AppTypography.mono(context, fontSize: 16)),
      ],
    );
  }
}

class _RowKV extends StatelessWidget {
  const _RowKV({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: p.muted),
        ),
        const Spacer(),
        Text(value, style: AppTypography.mono(context, fontSize: 12)),
      ],
    );
  }
}
