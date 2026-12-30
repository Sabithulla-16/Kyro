import 'dart:convert';
import 'dart:math' as math;

/// Human-readable formatting utilities for LocalMind.
abstract final class AppFormatters {
  static String bytes(int bytes, {int decimals = 1}) {
    if (bytes <= 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    final digitGroups = (math.log(bytes) / math.log(1024)).floor().clamp(
      0,
      units.length - 1,
    );
    final value = bytes / math.pow(1024, digitGroups);
    final precision = digitGroups == 0 ? 0 : decimals;
    return '${value.toStringAsFixed(precision)} ${units[digitGroups]}';
  }

  static String speed(double bytesPerSecond) {
    if (bytesPerSecond <= 0) return '—';
    return '${bytes(bytesPerSecond.round())}/s';
  }

  static String eta(int remainingBytes, double bytesPerSecond) {
    if (remainingBytes <= 0 || bytesPerSecond <= 0) return '—';
    final seconds = (remainingBytes / bytesPerSecond).ceil();
    if (seconds < 60) return '${seconds}s left';
    final mins = seconds ~/ 60;
    final remSec = seconds % 60;
    if (mins < 60) return '${mins}m ${remSec}s left';
    final hours = mins ~/ 60;
    final remMin = mins % 60;
    return '${hours}h ${remMin}m left';
  }

  static String duration(Duration d) {
    if (d.inMilliseconds < 1000) return '${d.inMilliseconds}ms';
    if (d.inSeconds < 60) {
      return '${(d.inMilliseconds / 1000).toStringAsFixed(1)}s';
    }
    return '${d.inMinutes}m ${d.inSeconds % 60}s';
  }

  static String relativeDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }
}

/// Buffers incomplete UTF-8 byte sequences between streamed native tokens
/// so multi-byte characters (emoji, accented letters, CJK) never corrupt.
class Utf8StreamBuffer {
  final List<int> _pending = [];

  /// Feeds raw bytes from the native runtime and returns any complete UTF-8 text.
  String add(List<int> bytes) {
    if (bytes.isEmpty) return '';
    _pending.addAll(bytes);

    final completeEnd = _findCompleteUtf8End(_pending);
    if (completeEnd == 0) return '';

    final chunk = _pending.sublist(0, completeEnd);
    _pending.removeRange(0, completeEnd);
    return utf8.decode(chunk, allowMalformed: true);
  }

  /// Flushes any remaining bytes at end-of-stream.
  String flush() {
    if (_pending.isEmpty) return '';
    final text = utf8.decode(_pending, allowMalformed: true);
    _pending.clear();
    return text;
  }

  void clear() => _pending.clear();

  static int _findCompleteUtf8End(List<int> data) {
    final len = data.length;
    if (len == 0) return 0;

    // Inspect up to the last 3 bytes for an incomplete multi-byte sequence.
    var i = len - 1;
    final limit = math.max(0, len - 4);
    while (i >= limit && (data[i] & 0xC0) == 0x80) {
      i--;
    }
    if (i < 0) return len; // All continuation bytes; let allowMalformed handle.

    final lead = data[i];
    int expected;
    if ((lead & 0x80) == 0) {
      expected = 1;
    } else if ((lead & 0xE0) == 0xC0) {
      expected = 2;
    } else if ((lead & 0xF0) == 0xE0) {
      expected = 3;
    } else if ((lead & 0xF8) == 0xF0) {
      expected = 4;
    } else {
      return len; // Invalid lead byte; allowMalformed handles replacement.
    }

    final available = len - i;
    return available < expected ? i : len;
  }
}
