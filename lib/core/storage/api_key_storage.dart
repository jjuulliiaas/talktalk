import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class ApiKeyStorage {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> delete();
}

/// Keeps the Gemini API key in the iOS Keychain / Android Keystore.
class SecureApiKeyStorage implements ApiKeyStorage {
  SecureApiKeyStorage([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const String _key = 'gemini_api_key';

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String key) => _storage.write(key: _key, value: key);

  @override
  Future<void> delete() => _storage.delete(key: _key);
}
