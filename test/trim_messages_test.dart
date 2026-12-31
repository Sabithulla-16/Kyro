import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/services/inference/inference_service.dart';

void main() {
  test(
    'trimMessagesToBudget drops multiple old turns at once (batch eviction)',
    () {
      final service = InferenceService();
      // Each message is ~100 chars (~25 tokens + 8 overhead = ~33 tokens).
      final turns = [
        for (var i = 0; i < 10; i++) ...[
          (role: 'user', content: 'User turn $i ${'a' * 88}'),
          (role: 'assistant', content: 'Assistant turn $i ${'b' * 83}'),
        ],
      ];

      final kept = service.trimMessagesToBudget(
        turns: turns,
        systemPrompt: 'System prompt.',
        contextLength: 600,
        reserveForReply: 128,
        hasImage: false,
      );

      expect(kept.isNotEmpty, isTrue);
      expect(kept.last.content, turns.last.content);
      // Trimmed history never starts with an orphaned assistant turn.
      expect(kept.first.role, 'user');
      // Batch eviction leaves headroom so several turns are dropped at once.
      expect(kept.length, lessThan(turns.length - 4));
    },
  );

  test('trimMessagesToBudget preserves all turns when within budget', () {
    final service = InferenceService();
    final turns = [
      (role: 'user', content: 'Hello'),
      (role: 'assistant', content: 'Hi there!'),
      (role: 'user', content: 'How are you?'),
    ];

    final kept = service.trimMessagesToBudget(
      turns: turns,
      systemPrompt: 'You are Kyro.',
      contextLength: 4096,
      reserveForReply: 512,
      hasImage: false,
    );

    expect(kept.length, turns.length);
  });

  test(
    'trimMessagesToBudget throws clear error if latest message alone exceeds budget',
    () {
      final service = InferenceService();
      final turns = [(role: 'user', content: 'x' * 5000)];

      expect(
        () => service.trimMessagesToBudget(
          turns: turns,
          systemPrompt: 'You are Kyro.',
          contextLength: 512,
          reserveForReply: 128,
          hasImage: false,
        ),
        throwsA(isA<InferenceException>()),
      );
    },
  );
}
