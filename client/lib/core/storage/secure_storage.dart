import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Backend abstraction for [SecureStorage] so it can be faked in tests.
abstract class SecureStorageBackend {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);
  Future<void> deleteAll();
}

/// Production backend backed by [FlutterSecureStorage].
class FlutterSecureStorageBackend implements SecureStorageBackend {
  const FlutterSecureStorageBackend();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  @override
  Future<String?> read(String key) async => await _storage.read(key: key);

  @override
  Future<void> delete(String key) async => await _storage.delete(key: key);

  @override
  Future<void> deleteAll() async => await _storage.deleteAll();
}

/// In-memory backend used in unit tests.
class InMemorySecureStorageBackend implements SecureStorageBackend {
  InMemorySecureStorageBackend({Map<String, String>? initial})
    : _store = Map<String, String>.from(initial ?? {});

  final Map<String, String> _store;

  @override
  Future<void> write(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _store.clear();
  }
}

/// Thin wrapper over a [SecureStorageBackend] for sensitive data (tokens).
class SecureStorage {
  /// Production storage using the real Flutter secure storage.
  SecureStorage([SecureStorageBackend? backend])
    : _backend = backend ?? const FlutterSecureStorageBackend();

  /// Shared production instance.
  static final SecureStorage instance = SecureStorage();

  final SecureStorageBackend _backend;

  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String rememberEmailKey = 'remember_email';

  /// Access token used to authorize API requests.
  Future<void> writeAccessToken(String token) async {
    await _backend.write(accessTokenKey, token);
  }

  Future<String?> readAccessToken() async =>
      await _backend.read(accessTokenKey);

  Future<void> deleteAccessToken() async =>
      await _backend.delete(accessTokenKey);

  /// Refresh token used to obtain a new access token.
  Future<void> writeRefreshToken(String token) async {
    await _backend.write(refreshTokenKey, token);
  }

  Future<String?> readRefreshToken() async =>
      await _backend.read(refreshTokenKey);

  Future<void> deleteRefreshToken() async =>
      await _backend.delete(refreshTokenKey);

  /// Email remembered for the login form (non-sensitive, convenience only).
  Future<void> saveRememberedEmail(String email) async {
    await _backend.write(rememberEmailKey, email);
  }

  Future<String?> readRememberedEmail() async =>
      await _backend.read(rememberEmailKey);

  Future<void> deleteRememberedEmail() async =>
      await _backend.delete(rememberEmailKey);

  /// Clears all stored credentials (e.g. on logout).
  Future<void> clearAll() async => await _backend.deleteAll();
}
