// lib/services/secure_token_storage.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// تخزين آمن للبيانات الحساسة (Tokens, API keys).
/// يستخدم Keychain على iOS و Keystore المشفر على Android.
class SecureTokenStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userApiKeyKey = 'user_api_key';

  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  static Future<String?> getAccessToken() async =>
      _storage.read(key: _accessTokenKey);

  static Future<String?> getRefreshToken() async =>
      _storage.read(key: _refreshTokenKey);

  static Future<void> saveUserApiKey(String key) async =>
      _storage.write(key: _userApiKeyKey, value: key);

  static Future<String?> getUserApiKey() async =>
      _storage.read(key: _userApiKeyKey);

  static Future<void> deleteAll() async => _storage.deleteAll();

  static Future<void> delete(String key) async => _storage.delete(key: key);
}
