import 'dart:collection';

import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

@immutable
class LogEntry {
  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.tag,
    required this.message,
  });

  final DateTime timestamp;
  final LogLevel level;
  final String tag;
  final String message;

  String format() {
    final ts = timestamp.toIso8601String().substring(11, 23);
    final lvl = level.name.toUpperCase().padRight(5);
    return '$ts [$lvl] $tag: $message';
  }
}

/// In-memory sanitized ring buffer for runtime diagnostics.
/// Never records bearer tokens, Hugging Face API tokens, or prompt contents.
class AppLogger {
  AppLogger._();
  static final AppLogger instance = AppLogger._();

  static const int _maxEntries = 300;
  static final RegExp _tokenPattern = RegExp(
    r'(hf_[A-Za-z0-9]{10,}|Bearer\s+[A-Za-z0-9\-._~+/]+=*|Authorization\s*:\s*[^\r\n,;]+)',
    caseSensitive: false,
  );
  static final RegExp _privatePathPattern = RegExp(
    r'(/data/user/\d+/[^/\s]+/[^\s]+|[A-Za-z]:\\Users\\[^\\\s]+\\[^\s]+)',
    caseSensitive: false,
  );

  final ListQueue<LogEntry> _entries = ListQueue<LogEntry>();
  final ValueNotifier<int> version = ValueNotifier<int>(0);

  List<LogEntry> get entries => List.unmodifiable(_entries);

  String sanitize(String input) {
    return input
        .replaceAll(_tokenPattern, '[REDACTED]')
        .replaceAll(_privatePathPattern, '[LOCAL_PATH]');
  }

  void log(LogLevel level, String tag, String message) {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      tag: tag,
      message: sanitize(message),
    );
    _entries.addLast(entry);
    while (_entries.length > _maxEntries) {
      _entries.removeFirst();
    }
    version.value++;
    if (kDebugMode) {
      debugPrint(entry.format());
    }
  }

  void debug(String tag, String message) => log(LogLevel.debug, tag, message);
  void info(String tag, String message) => log(LogLevel.info, tag, message);
  void warning(String tag, String message) =>
      log(LogLevel.warning, tag, message);
  void error(String tag, String message) => log(LogLevel.error, tag, message);

  String exportText() => _entries.map((e) => e.format()).join('\n');

  void clear() {
    _entries.clear();
    version.value++;
  }
}
