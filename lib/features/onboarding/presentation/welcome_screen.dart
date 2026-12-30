import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/kyro_logo.dart';

/// Screen 1 — Welcome
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screen,
            vertical: AppSpacing.lg,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.sizeOf(context).height -
                  MediaQuery.paddingOf(context).vertical -
                  AppSpacing.xxl,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header branding
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const KyroLogo(size: 26),
                    const SizedBox(width: AppSpacing.sm),
                    Text('LocalMind', style: textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Hero microchip artwork saved from Stitch
                Center(
                  child: ClipRRect(
                    borderRadius: AppRadii.cardLgBorder,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: AspectRatio(
                        aspectRatio: 1.25,
                        child: Image.asset(
                          'assets/images/processor_hero.png',
                          fit: BoxFit.cover,
                          semanticLabel: 'Brushed dark titanium AI processor',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Headline & benefits
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Intelligence. Without limits.',
                      style: textTheme.displaySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Powerful AI models, running privately on your device.',
                      style: textTheme.bodyMedium?.copyWith(color: p.secondary),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Divider(),
                    const SizedBox(height: AppSpacing.lg),
                    const _BenefitRow(
                      icon: AppIcons.wifiOff,
                      label: 'Runs completely offline',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const _BenefitRow(
                      icon: AppIcons.lock,
                      label: 'Your data stays on your device',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const _BenefitRow(
                      icon: AppIcons.hub,
                      label: 'Choose your own AI models',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // CTA
                Column(
                  children: [
                    FilledButton(
                      onPressed: () => context.push('/compatibility'),
                      child: const Text('Get Started'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'No account required. No cloud inference.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(color: p.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Icon(icon, size: 20, color: p.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}
