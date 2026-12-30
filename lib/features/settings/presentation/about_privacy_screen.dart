import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Screen 17 — About & Privacy
class AboutPrivacyScreen extends ConsumerWidget {
  const AboutPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final runtimeLabel = ref.watch(inferenceServiceProvider).runtimeInfoLabel;

    return Scaffold(
      appBar: AppBar(title: const Text('About & Privacy')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.sm,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: p.primarySoft,
                    borderRadius: AppRadii.cardLgBorder,
                    border: Border.all(color: p.primary.withValues(alpha: 0.4)),
                  ),
                  child: Icon(AppIcons.cpu, color: p.primary, size: 28),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'LocalMind',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snap) {
                    final info = snap.data;
                    final label = info != null
                        ? 'v${info.version} (${info.buildNumber})'
                        : 'v1.0.0';
                    return Text(
                      label,
                      style: AppTypography.mono(
                        context,
                        fontSize: 12,
                        color: p.muted,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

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
                Text(
                  'Privacy principles',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                const _Bullet(
                  'Inference runs locally on your Android device via llama.cpp.',
                ),
                const _Bullet(
                  'Conversations, attachments, and settings are stored only on your device in SQLite.',
                ),
                const _Bullet(
                  'Internet is used solely for Hugging Face model discovery and downloads.',
                ),
                const _Bullet(
                  'Optional Hugging Face tokens are stored in Android secure storage and sent only to huggingface.co.',
                ),
                const _Bullet(
                  'Downloaded models retain their individual upstream licences.',
                ),
              ],
            ),
          ),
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
                Text(
                  'Technology stack',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Flutter · Dart FFI · Riverpod · GoRouter · Drift (SQLite) · Dio · $runtimeLabel · Inter & JetBrains Mono',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: p.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () => context.push('/settings/licences'),
            icon: const Icon(AppIcons.fileText),
            label: const Text('View open-source licences'),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(AppIcons.dot, size: 6, color: p.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.secondary, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
