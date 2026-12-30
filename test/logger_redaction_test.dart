import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/utils/app_logger.dart';

void main() {
  test('AppLogger redacts Hugging Face tokens and bearer headers', () {
    final logger = AppLogger.instance;
    logger.clear();
    logger.info('Auth', 'Using token hf_abcdefghijklmnop12345');
    logger.info('HTTP', 'Authorization: Bearer secret_jwt_token_value');

    final exported = logger.exportText();
    expect(exported.contains('hf_abcdefghijklmnop12345'), isFalse);
    expect(exported.contains('secret_jwt_token_value'), isFalse);
    expect(exported.contains('[REDACTED]'), isTrue);
  });
}
