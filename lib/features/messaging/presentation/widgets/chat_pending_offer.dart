import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_offer_card.dart';

/// Le produit qui partira avec le prochain message, avec une croix pour le
/// retirer.
class ChatPendingOffer extends StatelessWidget {
  const ChatPendingOffer({
    super.key,
    required this.offer,
    required this.onRemove,
  });

  final MessageOffer offer;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 0),
      child: Row(
        children: [
          Expanded(child: ChatOfferCard(offer: offer)),
          IconButton(
            tooltip: l10n.chatOfferRemove,
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
