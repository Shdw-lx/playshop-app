import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';

/// Le produit à joindre au prochain message d'une conversation.
class PendingOffer {
  const PendingOffer(this.conversationId, this.offerId);
  final String conversationId;
  final String offerId;
}

class PendingOfferNotifier extends Notifier<PendingOffer?> {
  @override
  PendingOffer? build() => null;

  /// `offerId` nul : rien à joindre.
  void set(String conversationId, String? offerId) =>
      state = offerId == null ? null : PendingOffer(conversationId, offerId);

  void clear() => state = null;
}

final pendingOfferProvider =
    NotifierProvider<PendingOfferNotifier, PendingOffer?>(
      PendingOfferNotifier.new,
    );

/// Le produit en attente pour CETTE conversation, prêt à afficher.
final pendingMessageOfferProvider = FutureProvider.autoDispose
    .family<MessageOffer?, String>((ref, conversationId) async {
      final pending = ref.watch(pendingOfferProvider);
      if (pending == null || pending.conversationId != conversationId) {
        return null;
      }
      final o = await ref.watch(offerProvider(pending.offerId).future);
      if (o == null) return null;
      return MessageOffer(
        id: o.id,
        name: o.name,
        price: o.price,
        currencyCode: o.currency.code,
        thumbnailUrl: o.photoUrls.firstOrNull,
      );
    });
