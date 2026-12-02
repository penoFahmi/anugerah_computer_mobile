import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _tokenKey = 'sanctum_bearer_token';
  static const _baseUrlKey = 'api_base_url';

  static const _defaultAndroidOptions = AndroidOptions(
    resetOnError: true,
  );

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = {};

  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: _defaultAndroidOptions,
            );

  Future<String?> _safeRead(String key) async {
    try {
      final value = await _storage.read(key: key);
      if (value != null) {
        _memoryFallback[key] = value;
      }
      return value ?? _memoryFallback[key];
    } on PlatformException catch (e) {
      debugPrint('TokenStorage.read($key) gagal: ${e.code} ${e.message}');
      await _tryResetStorage();
      return _memoryFallback[key];
    } catch (e) {
      debugPrint('TokenStorage.read($key) error tak terduga: $e');
      return _memoryFallback[key];
    }
  }

  Future<void> _safeWrite(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _storage.write(key: key, value: value);
    } on PlatformException catch (e) {
      debugPrint('TokenStorage.write($key) gagal: ${e.code} ${e.message}');
      await _tryResetStorage();
      try {
        await _storage.write(key: key, value: value);
      } catch (_) {
        // Tetap aman dengan fallback memori agar aplikasi tidak crash di HP dengan KeyStore bermasalah
      }
    } catch (e) {
      debugPrint('TokenStorage.write($key) error tak terduga: $e');
    }
  }

  Future<void> _safeDelete(String key) async {
    _memoryFallback.remove(key);
    try {
      await _storage.delete(key: key);
    } catch (e) {
      debugPrint('TokenStorage.delete($key) gagal: $e');
      await _tryResetStorage();
    }
  }

  Future<void> _tryResetStorage() async {
    try {
      await _storage.deleteAll();
    } catch (_) {
      // Abaikan jika KeyStore perangkat memang tidak bisa direset
    }
  }

  Future<String?> getToken() => _safeRead(_tokenKey);

  Future<void> saveToken(String token) => _safeWrite(_tokenKey, token);

  Future<void> deleteToken() => _safeDelete(_tokenKey);

  Future<String?> getBaseUrl() => _safeRead(_baseUrlKey);

  Future<void> saveBaseUrl(String url) => _safeWrite(_baseUrlKey, url.trim());
}
