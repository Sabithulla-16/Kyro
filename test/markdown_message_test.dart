import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/features/chat/presentation/widgets/markdown_message.dart';

void main() {
  test('normalizeStreamingMarkdown closes odd fenced code blocks', () {
    const partial = 'Here is code:\n```dart\nvoid main() {}';
    expect(
      MarkdownMessage.normalizeStreamingMarkdown(partial, true),
      '$partial\n```',
    );
    expect(MarkdownMessage.normalizeStreamingMarkdown(partial, false), partial);
  });

  testWidgets('MarkdownMessage renders headings, lists, and code block copy', (
    tester,
  ) async {
    const sample = '''
# Hello LocalMind
- Item one
- Item two

```dart
void main() => print('hi');
```
''';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: SingleChildScrollView(child: MarkdownMessage(content: sample)),
        ),
      ),
    );

    expect(find.text('Hello LocalMind'), findsOneWidget);
    expect(find.text('dart'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
  });

  test('normalizeMathDelimiters converts LaTeX delimiters to dollar form', () {
    expect(
      MarkdownMessage.normalizeMathDelimiters(r'Area is \(A = \pi r^2\).'),
      r'Area is $A = \pi r^2$.',
    );
    expect(
      MarkdownMessage.normalizeMathDelimiters(r'\[E = mc^2\]').trim(),
      '\$\$\nE = mc^2\n\$\$',
    );
  });
}
