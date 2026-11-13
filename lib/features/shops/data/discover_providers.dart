import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';

/// Recherche et filtre en cours sur l'écran Découvrir.
class DiscoverQueryNotifier extends Notifier<OfferQuery> {
  @override
  OfferQuery build() => const OfferQuery();

  void setText(String text) => state = OfferQuery(text: text, kind: state.kind);

  void setKind(OfferKind? kind) =>
      state = OfferQuery(text: state.text, kind: kind);
}

final discoverQueryProvider =
    NotifierProvider<DiscoverQueryNotifier, OfferQuery>(
      DiscoverQueryNotifier.new,
    );
