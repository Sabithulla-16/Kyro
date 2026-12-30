import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores the optional user-provided Hugging Face access token in Android
/// secure storage (EncryptedSharedPreferences / Keystore).
/// Never log the returned token value.
class SecureTokenService {
  SecureTokenService([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _hfTokenKey = 'hf_access_token';
  final FlutterSecureStorage _storage;

  Future<String?> readHfToken() async {
    try {
      final value = await _storage.read(key: _hfTokenKey);
      if (value == null || value.trim().isEmpty) return null;
      return value.trim();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveHfToken(String token) async {
    await _storage.write(key: _hfTokenKey, value: token.trim());
  }

  Future<void> deleteHfToken() async {
    await _storage.delete(key: _hfTokenKey);
  }

  Future<bool> hasHfToken() async => (await readHfToken()) != null;
}
