import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';

String offerStatusLabel(OfferStatus s, AppLocalizations l10n) => switch (s) {
  OfferStatus.available => l10n.offerStatusAvailable,
  OfferStatus.outOfStock => l10n.offerStatusOutOfStock,
  OfferStatus.archived => l10n.offerStatusArchived,
  OfferStatus.temporarilyUnavailable => l10n.offerStatusUnavailable,
};

/// Menu d'une offre : changer son état, ouvrir sa fiche ou la supprimer.
Future<void> showOfferStatusSheet(
  BuildContext context, {
  required Offer offer,
  required ValueChanged<OfferStatus> onStatus,
  required VoidCallback onOpen,
  required VoidCallback onDelete,
}) => showPsSheet<void>(
  context,
  builder: (ctx) {
    final l10n = AppLocalizations.of(ctx);
    final p = ctx.ps;
    void close() => Navigator.of(ctx).pop();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              offer.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: PsText.section.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
          ),
          for (final status in OfferStatus.values)
            _Row(
              label: offerStatusLabel(status, l10n),
              selected: status == offer.status,
              onTap: () {
                close();
                if (status != offer.status) onStatus(status);
              },
            ),
          const SizedBox(height: 6),
          _Row(
            label: l10n.catalogOpenOffer,
            icon: Icons.open_in_new_rounded,
            onTap: () {
              close();
              onOpen();
            },
          ),
          _Row(
            label: l10n.postDelete,
            icon: Icons.delete_outline_rounded,
            danger: true,
            onTap: () {
              close();
              onDelete();
            },
          ),
        ],
      ),
    );
  },
);

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
    this.danger = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool selected;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final color = danger ? p.danger : p.textPrimary;
    return Material(
      color: PsGlass.fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: danger ? const Color(0x40F43F5E) : PsGlass.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 12,
              children: [
                if (icon != null)
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: danger
                          ? const Color(0x26F43F5E)
                          : const Color(0x12FFFFFF),
                    ),
                    child: Icon(icon, size: 20, color: color),
                  ),
                Expanded(
                  child: Text(
                    label,
                    style: PsText.bodyStrong.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [PsColors.accent, PsColors.accentBlue],
                      ),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
