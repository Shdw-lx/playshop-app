import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/core/storage/display_cache.dart';
import 'package:playshop_app/features/profile/data/dio_profile_repository.dart';
import 'package:playshop_app/features/profile/domain/profile_repository.dart';

/// Données de profil saisies par l'utilisateur, gardées sur l'appareil
/// EN ATTENDANT l'API (contenu public du profil seulement : jamais de jeton,
/// de pièce d'identité ni de donnée financière).
class ProfileLocalStore {
  ProfileLocalStore(this._cache);
  final DisplayCache _cache;

  static const _key = 'profile.me';

  Map<String, dynamic>? read() {
    final raw = _cache.read(_key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(Map<String, dynamic> value) =>
      _cache.write(_key, jsonEncode(value));

  Future<void> clear() => _cache.remove(_key);

  /// Inscription : on retient le nom saisi.
  Future<void> saveOnSignUp(String fullName) => write({
    'displayName': fullName,
    'memberSince': DateTime.now().toIso8601String(),
  });

  /// Connexion : si rien n'est connu sur cet appareil, profil minimal.
  Future<void> ensureOnSignIn([String displayName = '']) async {
    if (read() != null) return;
    await write({
      'displayName': displayName,
      'memberSince': DateTime.now().toIso8601String(),
    });
  }
}

final profileLocalStoreProvider = Provider<ProfileLocalStore>(
  (ref) => ProfileLocalStore(ref.watch(displayCacheProvider)),
);

String? _nonEmpty(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty ? null : t;
}

Uint8List? _decodeImage(Object? v) {
  if (v is! String || v.isEmpty) return null;
  try {
    return base64Decode(v);
  } catch (_) {
    return null;
  }
}

/// Implémentation locale (sans serveur) : AUCUNE donnée inventée. Les
/// publications et compteurs viendront de l'API ; pour un compte neuf ils
/// sont réellement vides.
class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._store);
  final ProfileLocalStore _store;

  @override
  Future<UserProfile> me() async {
    final m = _store.read() ?? const <String, dynamic>{};
    return UserProfile(
      id: 'local',
      displayName: _nonEmpty(m['displayName']) ?? '',
      handle: _nonEmpty(m['handle']),
      country: _nonEmpty(m['country']),
      bio: _nonEmpty(m['bio']),
      postCount: 0,
      followerCount: 0,
      followingCount: 0,
      roles: const {ProfileRole.client},
      memberSince:
          DateTime.tryParse((m['memberSince'] as String?) ?? '') ??
          DateTime.now(),
      avatarBytes: _decodeImage(m['avatar']),
      bannerBytes: _decodeImage(m['banner']),
    );
  }

  @override
  Future<UserProfile?> byUsername(String username) async => null;

  @override
  Future<UserProfile> updateMe(ProfileUpdate u) async {
    final m = Map<String, dynamic>.from(_store.read() ?? const {});
    void put(String key, String value) {
      final t = value.trim();
      if (t.isEmpty) {
        m.remove(key);
      } else {
        m[key] = t;
      }
    }

    put('displayName', u.displayName);
    put('handle', u.handle);
    put('bio', u.bio);
    put('country', u.country);
    if (u.avatarBytes != null) m['avatar'] = base64Encode(u.avatarBytes!);
    if (u.bannerBytes != null) m['banner'] = base64Encode(u.bannerBytes!);
    m.putIfAbsent('memberSince', () => DateTime.now().toIso8601String());
    await _store.write(m);
    return me();
  }

  @override
  Future<UsernameStatus> checkUsername(String username) async =>
      UsernameStatus.available;
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (kUseFakeApi) {
    // L'implémentation locale ne doit JAMAIS partir en production.
    if (ref.read(appConfigProvider).isProd) {
      throw UnimplementedError('USE_FAKE_API interdit en production.');
    }
    return LocalProfileRepository(ref.watch(profileLocalStoreProvider));
  }
  return DioProfileRepository(ref.watch(dioProvider));
});

// Dépendent de la session : déconnexion => les données sont jetées.
final myProfileProvider = FutureProvider.autoDispose<UserProfile>((ref) {
  ref.watch(sessionControllerProvider);
  return ref.watch(profileRepositoryProvider).me();
});

/// Profil public d'un autre utilisateur, par son @pseudo.
final publicProfileProvider = FutureProvider.autoDispose
    .family<UserProfile?, String>(
      (ref, username) =>
          ref.watch(profileRepositoryProvider).byUsername(username),
    );
