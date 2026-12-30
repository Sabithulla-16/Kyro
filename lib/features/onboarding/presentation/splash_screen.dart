import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_logger.dart';

/// Refined Warm Titanium splash screen held for ~2.5 seconds while startup
/// database recovery runs in parallel. Respects reduced-motion settings.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final minDelay = Future<void>.delayed(AppMotion.splashHold);
    String nextRoute = '/welcome';

    try {
      final db = ref.read(databaseProvider);
      await db.recoverOnStartup();
      final onboarded = await db.getSetting('onboarding_complete');
      AppLogger.instance.info(
        'Startup',
        'Recovery complete (onboarding_complete=${onboarded ?? 'false'})',
      );
      nextRoute = onboarded == 'true' ? '/explore' : '/welcome';
    } catch (e) {
      AppLogger.instance.error('Startup', 'Recovery error: $e');
      nextRoute = '/welcome';
    }

    await minDelay;
    if (!mounted) return;
    context.go(nextRoute);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _controller, curve: AppMotion.curve),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(
              CurvedAnimation(parent: _controller, curve: AppMotion.curve),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: p.primarySoft,
                        borderRadius: AppRadii.cardLgBorder,
                        border: Border.all(
                          color: p.primary.withValues(alpha: 0.5),
                          width: 1.2,
                        ),
                      ),
                      child: Icon(AppIcons.cpu, color: p.primary, size: 34),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text('LocalMind', style: textTheme.displaySmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Intelligence. Without limits.',
                      style: textTheme.bodyMedium?.copyWith(color: p.muted),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    SizedBox(
                      width: 120,
                      child: ClipRRect(
                        borderRadius: AppRadii.pillBorder,
                        child: LinearProgressIndicator(
                          minHeight: 3,
                          color: p.primary,
                          backgroundColor: p.elevated,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
