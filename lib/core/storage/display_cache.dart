import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cache d'AFFICHAGE uniquement (lecture hors ligne de contenus publics) et
/// brouillons NON sensibles. Interdit : jetons, pièces d'identité, soldes,
/// codes de retrait, données de paiement. Le serveur reste la source de vérité.
abstract interface class DisplayCache {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class SharedPrefsDisplayCache implements DisplayCache {
  SharedPrefsDisplayCache(this._prefs);
  final SharedPreferences _prefs;

  static const _prefix = 'cache.';

  @override
  String? read(String key) => _prefs.getString('$_prefix$key');

  @override
  Future<void> write(String key, String value) =>
      _prefs.setString('$_prefix$key', value);

  @override
  Future<void> remove(String key) => _prefs.remove('$_prefix$key');
}

/// Surchargé dans bootstrap() après `SharedPreferences.getInstance()`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

final displayCacheProvider = Provider<DisplayCache>(
  (ref) => SharedPrefsDisplayCache(ref.watch(sharedPreferencesProvider)),
);
