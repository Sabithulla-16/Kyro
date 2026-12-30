import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/utils/formatters.dart';

void main() {
  test('Utf8StreamBuffer reconstructs split emoji and multi-byte chars', () {
    final buffer = Utf8StreamBuffer();
    final bytes = utf8.encode('Hi café 🚀!');
    final out = StringBuffer();

    // Feed 1 byte at a time to simulate arbitrary token chunk splits.
    for (final b in bytes) {
      out.write(buffer.add([b]));
    }
    out.write(buffer.flush());

    expect(out.toString(), 'Hi café 🚀!');
  });
}
