import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/storage/display_cache.dart';

/// Mémorise que les écrans de bienvenue ont été vus (donnée non sensible).
class OnboardingStore {
  OnboardingStore(this._cache);
  final DisplayCache _cache;

  static const _key = 'onboarding.seen';

  /// Développement : `--dart-define=FORCE_WELCOME=true` les affiche à chaque lancement.
  static const _forceWelcome = bool.fromEnvironment('FORCE_WELCOME');

  bool get seen => !_forceWelcome && _cache.read(_key) == '1';

  Future<void> markSeen() => _cache.write(_key, '1');
}

final onboardingStoreProvider = Provider<OnboardingStore>(
  (ref) => OnboardingStore(ref.watch(displayCacheProvider)),
);
