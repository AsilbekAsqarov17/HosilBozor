import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small values kept on the phone. Tests use their own.
abstract interface class Store {
  Future<String?> read(String key);
  Future<void> write(String key, String? value);
}

class SecureStore implements Store {
  const SecureStore();

  static const _storage = FlutterSecureStorage();

  /// A phone that can no longer read its saved session asks the person to sign in again.
  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } on Exception {
      return null;
    }
  }

  @override
  Future<void> write(String key, String? value) =>
      value == null ? _storage.delete(key: key) : _storage.write(key: key, value: value);
}
