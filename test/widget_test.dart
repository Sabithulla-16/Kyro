import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/core/widgets/state_view.dart';
import 'package:localmind/features/onboarding/presentation/welcome_screen.dart';

void main() {
  testWidgets('WelcomeScreen renders in dark and light themes', (tester) async {
    for (final theme in [AppTheme.dark(), AppTheme.light()]) {
      await tester.pumpWidget(
        MaterialApp(theme: theme, home: const WelcomeScreen()),
      );
      expect(find.text('LocalMind'), findsOneWidget);
      expect(find.text('Intelligence. Without limits.'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
    }
  });

  testWidgets('StateView renders offline state with retry button', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: StateView.offline(onAction: () => retried = true)),
      ),
    );
    expect(find.text('You are offline'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });
}
