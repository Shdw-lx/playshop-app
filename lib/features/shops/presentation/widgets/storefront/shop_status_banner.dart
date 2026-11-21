import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';

/// État de la boutique, visible seulement par son propriétaire.
class ShopStatusBanner extends StatelessWidget {
  const ShopStatusBanner({super.key, required this.status});
  final ShopStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = switch (status) {
      ShopStatus.active => null,
      ShopStatus.draft => l10n.shopStatusDraft,
      ShopStatus.pendingVerification => l10n.shopStatusPending,
      ShopStatus.restricted => l10n.shopStatusRestricted,
      ShopStatus.suspended => l10n.shopStatusSuspended,
      ShopStatus.closed => l10n.shopStatusClosed,
    };
    if (text == null) return const SizedBox.shrink();

    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: PsBrand.amber.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PsBrand.amber.withValues(alpha: .45)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: PsBrand.amber),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
