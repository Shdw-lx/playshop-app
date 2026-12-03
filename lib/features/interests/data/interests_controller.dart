import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/storage/display_cache.dart';
import 'package:playshop_app/features/interests/domain/interest.dart';

/// Nombre minimal de sujets à choisir.
const minInterests = 3;

/// Centres d'intérêt de l'utilisateur, gardés sur l'appareil en attendant
/// un endpoint serveur.
class InterestsController extends Notifier<List<Interest>> {
  static const _key = 'profile.interests';
  static const _seenKey = 'profile.interests.seen';

  @override
  List<Interest> build() {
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

  Future<void> save(List<Interest> chosen) async {
    state = chosen;
    final cache = ref.read(displayCacheProvider);
    await cache.write(_key, jsonEncode([for (final i in chosen) i.toJson()]));
    await cache.write(_seenKey, '1');
  }

  /// « Passer » : on ne repropose pas l'écran après l'inscription.
  Future<void> markSeen() =>
      ref.read(displayCacheProvider).write(_seenKey, '1');
}

final interestsProvider = NotifierProvider<InterestsController, List<Interest>>(
  InterestsController.new,
);
