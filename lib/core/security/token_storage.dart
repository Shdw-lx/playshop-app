import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Les jetons ne vivent QUE dans le stockage sécurisé de l'OS
/// (Keychain / Keystore), jamais dans SharedPreferences ni dans les logs.
abstract interface class TokenStorage {
  Future<String?> readAccessToken();
  Future<String?> readRefreshToken();
  Future<void> save({required String accessToken, String? refreshToken});
  Future<void> clear();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _accessKey = 'auth.access_token';
  static const _refreshKey = 'auth.refresh_token';

  // Copie en mémoire : une lecture douteuse du stockage ne vide pas le jeton.
  String? _access;
  String? _refresh;
  Future<void>? _loading;

  /// Une seule lecture à la fois, partagée par tous les appelants.
  Future<void> _load() => _loading ??= (() async {
    _access = await _storage.read(key: _accessKey);
    _refresh = await _storage.read(key: _refreshKey);
  })().whenComplete(() => _loading = null);

  @override
  Future<String?> readAccessToken() async {
    if (_access == null) await _load();
    return _access;
  }

  @override
  Future<String?> readRefreshToken() async {
    if (_refresh == null) await _load();
    return _refresh;
  }

  @override
  Future<void> save({required String accessToken, String? refreshToken}) async {
    _access = accessToken;
    if (refreshToken != null) _refresh = refreshToken;
    await _storage.write(key: _accessKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshKey, value: refreshToken);
    }
  }

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(),
);
