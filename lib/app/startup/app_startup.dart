import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/feed/data/feed_layout_provider.dart';

const _patience = Duration(seconds: 8);

/// Attend que la session ne soit plus « inconnue » (jeton retrouvé ou absent).
Future<SessionStatus> _settledSession(Ref ref) {
  final now = ref.read(sessionControllerProvider);
  if (now != SessionStatus.unknown) return Future.value(now);
  final done = Completer<SessionStatus>();
  final sub = ref.listen(sessionControllerProvider, (_, next) {
    if (next != SessionStatus.unknown && !done.isCompleted) {
      done.complete(next);
    }
  });
  ref.onDispose(sub.close);
  return done.future;
}

/// Ce que le splash charge avant d'ouvrir l'app. Une erreur ou un délai
/// dépassé n'empêche jamais d'entrer : l'écran concerné gèrera son erreur.
final appStartupProvider = FutureProvider<void>((ref) async {
  final status = await _settledSession(ref)
      .timeout(_patience, onTimeout: () => SessionStatus.signedOut);

  Future<void> safe(Future<Object?> work) async {
    try {
      await work.timeout(_patience);
    } catch (_) {}
  }

  await Future.wait([
    safe(ref.watch(feedControllerProvider.future)),
    if (status == SessionStatus.signedIn) ...[
      safe(ref.watch(myProfileProvider.future)),
      safe(ref.watch(myShopsProvider.future)),
      safe(ref.read(feedLayoutProvider.notifier).load()),
    ],
  ]);
});
