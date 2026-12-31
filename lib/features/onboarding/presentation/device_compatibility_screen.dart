import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_view.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../services/compatibility/compatibility_service.dart';
import '../../../services/storage/device_info_service.dart';

/// Screen 2 — Device Compatibility
class DeviceCompatibilityScreen extends ConsumerWidget {
  const DeviceCompatibilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final infoAsync = ref.watch(deviceHardwareInfoProvider);
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(title: const Text('Device Compatibility')),
      body: SafeArea(
        child: infoAsync.when(
          loading: () => const StateView.loading(
            title: 'Inspecting hardware…',
            message: 'Checking CPU architecture, RAM and storage.',
          ),
          error: (err, _) => StateView.error(
            title: 'Could not read device info',
            message: err.toString(),
            onAction: () => ref.invalidate(deviceHardwareInfoProvider),
          ),
          data: (info) => _CompatibilityBody(info: info, palette: p),
        ),
      ),
    );
  }
}

class _CompatibilityBody extends StatelessWidget {
  const _CompatibilityBody({required this.info, required this.palette});
  final DeviceHardwareInfo info;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const compat = ModelCompatibilityService();
    final fit1b = compat.evaluate(
      device: info,
      paramBillions: 1.5,
      mode: CompatibilityMode.deviceFit,
    );
    final fit3b = compat.evaluate(
      device: info,
      paramBillions: 3.0,
      mode: CompatibilityMode.deviceFit,
    );
    final fit7b = compat.evaluate(
      device: info,
      paramBillions: 7.0,
      mode: CompatibilityMode.deviceFit,
    );

    final String readinessLabel;
    final StatusTone readinessTone;
    if (!info.is64Bit && info.sdkInt > 0) {
      readinessLabel = 'Limited (32-bit)';
      readinessTone = StatusTone.warning;
    } else if (fit7b.isRecommendedOrCompatible) {
      readinessLabel = 'Ready for up to 7B (est.)';
      readinessTone = StatusTone.success;
    } else if (fit3b.isRecommendedOrCompatible) {
      readinessLabel = 'Ready for 1B–3B (est.)';
      readinessTone = StatusTone.success;
    } else if (fit1b.fitsInRam) {
      readinessLabel = 'Best for ~1B models (est.)';
      readinessTone = StatusTone.warning;
    } else if (fit1b.level == CompatibilityLevel.unknown) {
      readinessLabel = 'RAM Unknown';
      readinessTone = StatusTone.neutral;
    } else {
      readinessLabel = 'Limited memory';
      readinessTone = StatusTone.error;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      children: [
        Text('Hardware check', style: textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Compatibility is estimated per model and quantization against available memory.',
          style: textTheme.bodySmall?.copyWith(color: palette.muted),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Readiness summary card
        Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: AppRadii.cardLgBorder,
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: readinessLabel,
                tone: readinessTone,
                showDot: true,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(info.deviceModel, style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${info.cpuCores} CPU cores · Recommended threads: ${info.recommendedThreads}',
                style: textTheme.bodySmall?.copyWith(color: palette.secondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Specs list
        Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: AppRadii.cardBorder,
            border: Border.all(color: palette.border),
          ),
          child: Column(
            children: [
              _SpecRow(
                icon: AppIcons.cpu,
                label: 'Processor / SoC',
                value: info.socName,
              ),
              const Divider(),
              _SpecRow(
                icon: AppIcons.cpu,
                label: 'CPU Architecture',
                value: info.cpuAbi,
              ),
              const Divider(),
              _SpecRow(
                icon: AppIcons.hardDrive,
                label: 'Total RAM',
                value: info.totalRamBytes > 0
                    ? AppFormatters.bytes(info.totalRamBytes)
                    : 'Not reported',
              ),
              const Divider(),
              _SpecRow(
                icon: AppIcons.gauge,
                label: 'Available RAM',
                value: info.availableRamBytes > 0
                    ? '${AppFormatters.bytes(info.availableRamBytes)} (est.)'
                    : 'Not reported',
              ),
              const Divider(),
              _SpecRow(
                icon: AppIcons.folder,
                label: 'Available Storage',
                value: info.availableStorageBytes > 0
                    ? AppFormatters.bytes(info.availableStorageBytes)
                    : 'Not reported',
              ),
              const Divider(),
              _SpecRow(
                icon: AppIcons.monitor,
                label: 'OS Version',
                value: info.androidVersion,
              ),
              const Divider(),
              _SpecRow(
                icon: AppIcons.layers,
                label: 'Runtime Backend',
                value: 'llama.cpp (CPU baseline)',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Note: Smaller models (1B–3B Q4_K_M) generally fit better on mobile RAM than larger 7B+ variants.',
          style: textTheme.bodySmall?.copyWith(color: palette.muted),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed: () => context.push('/setup'),
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: p.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.secondary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.mono(context, fontSize: 12, color: p.text),
            ),
          ),
        ],
      ),
    );
  }
}
