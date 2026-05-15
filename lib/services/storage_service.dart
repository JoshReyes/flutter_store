import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  /// Save a value securely
  static Future<void> save(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  /// Retrieve a value securely
  static Future<String?> get(String key) async {
    return await _storage.read(key: key);
  }

  /// Delete a value
  static Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  /// Delete all values
  static Future<void> deleteAll() async {
    await _storage.deleteAll();
  }

  /// Check if a key exists
  static Future<bool> containsKey(String key) async {
    return await _storage.containsKey(key: key);
  }
}