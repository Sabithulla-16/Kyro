import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/app_logger.dart';
import '../../../core/widgets/app_toast.dart';

/// Runtime diagnostics & sanitized log viewer (tokens/prompts redacted).
class DiagnosticsScreen extends ConsumerWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final inference = ref.watch(inferenceServiceProvider);
    final logger = AppLogger.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Runtime Diagnostics'),
        actions: [
          IconButton(
            tooltip: 'Copy logs',
            icon: const Icon(AppIcons.copy),
            onPressed: () {
              final text = logger.entries
                  .where((e) => e.tag.toUpperCase() != 'HF')
                  .map((e) => e.format())
                  .join('\n');
              Clipboard.setData(ClipboardData(text: text));
              showAppToast(context, 'Runtime logs copied');
            },
          ),
          IconButton(
            tooltip: 'Clear logs',
            icon: const Icon(AppIcons.trash),
            onPressed: logger.clear,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screen),
            child: Container(
              width: double.infinity,
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: AppRadii.cardBorder,
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'RUNTIME STATUS',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    inference.runtimeInfoLabel,
                    style: AppTypography.mono(context, fontSize: 12),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Native available: ${inference.isNativeAvailable} · Loaded: ${inference.isLoaded}',
                    style: AppTypography.mono(
                      context,
                      fontSize: 11,
                      color: p.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: logger.version,
              builder: (context, _, _) {
                final entries = logger.entries
                    .where((e) => e.tag.toUpperCase() != 'HF')
                    .toList(growable: false)
                    .reversed
                    .toList(growable: false);
                if (entries.isEmpty) {
                  return Center(
                    child: Text(
                      'No runtime log entries recorded yet.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: p.muted),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    0,
                    AppSpacing.screen,
                    AppSpacing.xl,
                  ),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final e = entries[i];
                    final color = switch (e.level) {
                      LogLevel.error => p.error,
                      LogLevel.warning => p.warning,
                      LogLevel.info => p.info,
                      LogLevel.debug => p.muted,
                    };
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        e.format(),
                        style: AppTypography.mono(
                          context,
                          fontSize: 11,
                          color: color,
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
