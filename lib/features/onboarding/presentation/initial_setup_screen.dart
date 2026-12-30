import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';

/// Screen 3 — Initial Setup
class InitialSetupScreen extends ConsumerStatefulWidget {
  const InitialSetupScreen({super.key});

  @override
  ConsumerState<InitialSetupScreen> createState() => _InitialSetupScreenState();
}

class _InitialSetupScreenState extends ConsumerState<InitialSetupScreen> {
  String _themeMode = 'dark';
  String _preset = 'balanced';
  String _recommendation = 'compatible';
  bool _saving = false;

  Future<void> _finish() async {
    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    await db.setSetting('theme_mode', _themeMode);
    await db.setSetting('performance_preset', _preset);
    await db.setSetting('recommendation_pref', _recommendation);
    await db.setSetting('onboarding_complete', 'true');
    await db.saveInferenceSettings(
      InferenceSettingsCompanion(
        id: const Value('global'),
        performancePreset: Value(_preset),
      ),
    );
    if (!mounted) return;
    context.go('/explore');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Initial Setup')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.sm,
            AppSpacing.screen,
            AppSpacing.xl,
          ),
          children: [
            Text('Make it yours', style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Choose how LocalMind looks and behaves. You can change these anytime in Settings.',
              style: textTheme.bodySmall?.copyWith(color: p.muted),
            ),
            const SizedBox(height: AppSpacing.xl),

            Text('Appearance', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                for (final opt in const [
                  ('light', 'Light', AppIcons.sun),
                  ('dark', 'Dark', AppIcons.moon),
                  ('system', 'System', AppIcons.monitor),
                ]) ...[
                  Expanded(
                    child: _ChoiceTile(
                      label: opt.$2,
                      icon: opt.$3,
                      selected: _themeMode == opt.$1,
                      onTap: () {
                        setState(() => _themeMode = opt.$1);
                        ref
                            .read(databaseProvider)
                            .setSetting('theme_mode', opt.$1);
                      },
                    ),
                  ),
                  if (opt.$1 != 'system') const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            Text('Default performance preset', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.md),
            for (final opt in const [
              (
                'balanced',
                'Balanced',
                'Good mix of response speed and output quality.',
              ),
              ('faster', 'Faster', 'Shorter context and faster token output.'),
              (
                'quality',
                'Higher Quality',
                'Larger context window for detailed answers.',
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _RadioCard(
                  title: opt.$2,
                  subtitle: opt.$3,
                  selected: _preset == opt.$1,
                  onTap: () => setState(() => _preset = opt.$1),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),

            Text('Model recommendations', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.md),
            for (final opt in const [
              (
                'compatible',
                'Prioritise compatible models',
                'Highlight models estimated to fit your available RAM.',
              ),
              (
                'all',
                'Show all GGUF models',
                'Display the full Hugging Face GGUF catalogue.',
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _RadioCard(
                  title: opt.$2,
                  subtitle: opt.$3,
                  selected: _recommendation == opt.$1,
                  onTap: () => setState(() => _recommendation = opt.$1),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),

            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: p.primarySoft.withValues(alpha: 0.6),
                borderRadius: AppRadii.cardBorder,
                border: Border.all(color: p.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcons.shield, color: p.primary, size: 20),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Local inference runs privately on your phone. Internet is only used when browsing or downloading models from Hugging Face.',
                      style: textTheme.bodySmall?.copyWith(color: p.text),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _saving ? null : _finish,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Finish Setup'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? p.primarySoft : p.surface,
          borderRadius: AppRadii.cardBorder,
          border: Border.all(
            color: selected ? p.primary : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? p.primary : p.muted),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? p.primary : p.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadioCard extends StatelessWidget {
  const _RadioCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardBorder,
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: selected ? p.primarySoft.withValues(alpha: 0.45) : p.surface,
          borderRadius: AppRadii.cardBorder,
          border: Border.all(color: selected ? p.primary : p.border),
        ),
        child: Row(
          children: [
            Icon(
              selected ? AppIcons.checkCircle : AppIcons.circle,
              color: selected ? p.primary : p.muted,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: p.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
