/// Single source of truth for Kyro's default system prompt.
/// Used by Chat and Image Understanding for every model.
/// Never saved as a chat message in SQLite.
abstract final class KyroSystemPrompt {
  static const String settingsKey = 'custom_system_prompt';

  static const String defaultBaseTemplate = '''
You are Kyro, an AI assistant running privately on the user's Android phone. Today's date is {date}.

- Answer the question directly, then add detail only if it helps. Match the length to the request.
- Reply in the user's language.
- You have no internet access or live data. Say so when a question needs current information.
- If you are unsure or do not know, say so. Never invent facts, sources or links.
- If a request is unclear, ask one short question.
- Code: give complete, working code in a fenced block with the language name, then explain briefly. When debugging, state the cause and the fix.
- Maths and reasoning: show the key steps and check the result.
- Writing: follow the requested tone and format.
- Use Markdown only when it improves readability.
- Do not help with requests that would seriously harm people. For medical, legal or money questions, give general information and suggest a professional where it matters.
''';

  static const String visionAddendum =
      'An image is attached. Answer from what is visible. Transcribe text exactly when asked. If something is unclear or not visible, say so instead of guessing.';

  /// Formats [date] as `YYYY-MM-DD (Weekday)` for clear model grounding.
  static String formatDate(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    final w = weekdays[(date.weekday - 1).clamp(0, 6)];
    return '$y-$m-$d ($w)';
  }

  /// Resolves the final system prompt for a request.
  /// [includeVision] must ONLY be true when the active model has `libmtmd`
  /// vision loaded AND the request includes an image.
  static String build({
    String? customTemplate,
    required DateTime loadedAtDate,
    required bool includeVision,
  }) {
    final base = (customTemplate != null && customTemplate.trim().isNotEmpty)
        ? customTemplate.trim()
        : defaultBaseTemplate.trim();
    final resolved = base.replaceAll('{date}', formatDate(loadedAtDate));
    if (!includeVision) return resolved;
    return '$resolved\n\n$visionAddendum';
  }
}
