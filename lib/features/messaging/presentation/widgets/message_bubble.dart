import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_images.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_offer_card.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/conversation_tile.dart';

/// Une bulle qui épouse la longueur du texte, avec l'avatar de l'auteur, l'heure
/// et l'accusé : horloge (envoi), ✓ envoyé, ✓✓ reçu, ✓✓ bleu lu.
/// Photos et produit joint s'affichent au-dessus du texte.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.avatar,
    required this.onRetry,
  });

  final ChatMessage message;
  final Widget avatar;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = message;
    final offer = m.offer;
    const round = Radius.circular(20);
    const tail = Radius.circular(6);

    final status = switch (m.status) {
      MessageStatus.sending => (Icons.schedule_rounded, l10n.chatStatusSending),
      MessageStatus.sent => (Icons.done_rounded, l10n.chatStatusSent),
      MessageStatus.delivered => (
        Icons.done_all_rounded,
        l10n.chatStatusDelivered,
      ),
      MessageStatus.read => (Icons.done_all_rounded, l10n.chatStatusRead),
      MessageStatus.failed => (Icons.error_outline_rounded, l10n.chatFailed),
    };
    final failed = m.status == MessageStatus.failed;
    final read = m.status == MessageStatus.read;

    final bubble = GestureDetector(
      onTap: failed ? onRetry : null,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: math.min(MediaQuery.sizeOf(context).width * .66, 460.0),
        ),
        padding: const EdgeInsets.fromLTRB(16, 11, 14, 8),
        decoration: BoxDecoration(
          gradient: m.mine ? PsBrand.vivid : null,
          color: m.mine ? null : const Color(0xFF1B1740),
          border: m.mine ? null : Border.all(color: PsBrand.fieldBorder),
          borderRadius: BorderRadius.only(
            topLeft: round,
            topRight: round,
            bottomLeft: m.mine ? round : tail,
            bottomRight: m.mine ? tail : round,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 6,
          children: [
            if (m.hasImages)
              ChatImages(urls: m.imageUrls, bytes: m.localImages),
            if (offer != null) ChatOfferCard(offer: offer),
            if (m.text.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  m.text,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.3,
                    color: Colors.white,
                  ),
                ),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Text(
                  failed ? l10n.chatFailed : messageTime(context, m.sentAt),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: failed ? PsBrand.error : Colors.white70,
                  ),
                ),
                if (m.mine)
                  Icon(
                    status.$1,
                    size: 15,
                    color: failed
                        ? PsBrand.error
                        : (read ? const Color(0xFF7DD3FC) : Colors.white70),
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    return Semantics(
      label:
          '${m.hasImages ? '${l10n.chatImageLabel}, ' : ''}'
          '${offer != null ? '${offer.name}, ' : ''}${m.text}, '
          '${messageTime(context, m.sentAt)}'
          '${m.mine ? ', ${status.$2}' : ''}',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: m.mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: [
          if (!m.mine) avatar,
          Flexible(child: bubble),
          if (m.mine) avatar,
        ],
      ),
    );
  }
}
