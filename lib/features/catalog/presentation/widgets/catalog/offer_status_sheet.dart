import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';

String offerStatusLabel(OfferStatus s, AppLocalizations l10n) => switch (s) {
  OfferStatus.available => l10n.offerStatusAvailable,
  OfferStatus.outOfStock => l10n.offerStatusOutOfStock,
  OfferStatus.archived => l10n.offerStatusArchived,
  OfferStatus.temporarilyUnavailable => l10n.offerStatusUnavailable,
};

/// Petit menu d'une offre : changer son état ou ouvrir sa fiche.
Future<void> showOfferStatusSheet(
  BuildContext context, {
  required Offer offer,
  required ValueChanged<OfferStatus> onStatus,
  required VoidCallback onOpen,
  required VoidCallback onDelete,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                offer.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            for (final status in OfferStatus.values)
              ListTile(
                title: Text(
                  offerStatusLabel(status, l10n),
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: status == offer.status
                    ? const Icon(Icons.check_rounded, color: PsBrand.link)
                    : null,
                onTap: () {
                  Navigator.of(ctx).pop();
                  if (status != offer.status) onStatus(status);
                },
              ),
            const Divider(color: PsBrand.fieldBorder),
            ListTile(
              title: Text(
                l10n.catalogOpenOffer,
                style: const TextStyle(color: PsBrand.link),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                onOpen();
              },
            ),
            ListTile(
              title: Text(
                l10n.postDelete,
                style: const TextStyle(color: PsBrand.error),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                onDelete();
              },
            ),
          ],
        ),
      ),
    ),
  );
}
