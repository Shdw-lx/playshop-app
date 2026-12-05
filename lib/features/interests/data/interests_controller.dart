import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/core/storage/display_cache.dart';
import 'package:playshop_app/features/interests/domain/interest.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';

/// Nombre minimal de sujets à choisir.
const minInterests = 3;

/// Centres d'intérêt de l'utilisateur : le serveur (/profiles/me/interests)
/// fait foi ; une copie sur l'appareil sert à l'affichage immédiat.
class InterestsController extends Notifier<List<Interest>> {
  static const _key = 'profile.interests';
  static const _seenKey = 'profile.interests.seen';

  @override
  List<Interest> build() {
    final status = ref.watch(sessionControllerProvider);
    if (status != SessionStatus.signedIn) return const [];
    _load();
    return _cached();
  }

  List<Interest> _cached() {
    final raw = ref.read(displayCacheProvider).read(_key);
    if (raw == null) return const [];
    try {
      return [
        for (final m in jsonDecode(raw) as List<dynamic>) ?Interest.fromJson(m),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _remember(List<Interest> chosen) => ref
      .read(displayCacheProvider)
      .write(_key, jsonEncode([for (final i in chosen) i.toJson()]));

  /// Lit le choix sur le serveur. S'il est vide alors qu'un choix existe
  /// sur l'appareil (fait avant le branchement), on l'envoie au serveur.
  Future<void> _load() async {
    try {
      final res = await ref
          .read(dioProvider)
          .get<List<dynamic>>(ApiEndpoints.profileInterests);
      final ids = {
        for (final id in res.data ?? const [])
          if (id is String) id,
      };
      if (ids.isEmpty && state.isNotEmpty) {
        await _push(state);
        return;
      }
      final all = await ref.read(shopCategoriesProvider.future);
      if (!ref.mounted) return;
      final chosen = [
        for (final c in all)
          if (ids.contains(c.id)) Interest(id: c.id, name: c.name),
      ];
      state = chosen;
      await _remember(chosen);
      if (chosen.isNotEmpty) {
        await ref.read(displayCacheProvider).write(_seenKey, '1');
      }
    } catch (_) {
      // Hors ligne : on garde la copie de l'appareil.
    }
  }

  Future<bool> _push(List<Interest> chosen) async {
    try {
      await ref
          .read(dioProvider)
          .put<void>(
            ApiEndpoints.profileInterests,
            data: {
              'categoryIds': [for (final i in chosen) i.id],
            },
          );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Garde le choix sur l'appareil puis l'envoie au serveur.
  /// Renvoie faux si le serveur a refusé (le choix reste local).
  Future<bool> save(List<Interest> chosen) async {
    state = chosen;
    await _remember(chosen);
    await ref.read(displayCacheProvider).write(_seenKey, '1');
    return _push(chosen);
  }

  /// « Passer » : on ne repropose pas l'écran après l'inscription.
  Future<void> markSeen() =>
      ref.read(displayCacheProvider).write(_seenKey, '1');

  /// Déconnexion : le choix de l'appareil ne doit pas passer au compte suivant.
  Future<void> clear() async {
    state = const [];
    final cache = ref.read(displayCacheProvider);
    await cache.remove(_key);
    await cache.remove(_seenKey);
  }
}

final interestsProvider = NotifierProvider<InterestsController, List<Interest>>(
  InterestsController.new,
);
