import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/config/system_prompt.dart';

void main() {
  test(
    'KyroSystemPrompt injects formatted date and excludes vision by default',
    () {
      final prompt = KyroSystemPrompt.build(
        loadedAtDate: DateTime(2026, 12, 30),
        includeVision: false,
      );
      expect(prompt, contains('You are Kyro'));
      expect(prompt, contains('2026-12-30 (Wednesday)'));
      expect(prompt, isNot(contains('An image is attached')));
    },
  );

  test(
    'KyroSystemPrompt appends vision instructions only when includeVision is true',
    () {
      final prompt = KyroSystemPrompt.build(
        loadedAtDate: DateTime(2026, 12, 30),
        includeVision: true,
      );
      expect(prompt, contains('An image is attached.'));
    },
  );

  test('KyroSystemPrompt supports custom template with {date} placeholder', () {
    final prompt = KyroSystemPrompt.build(
      customTemplate: 'Custom assistant on {date}.',
      loadedAtDate: DateTime(2026, 1, 15),
      includeVision: false,
    );
    expect(prompt, 'Custom assistant on 2026-01-15 (Thursday).');
  });
}
