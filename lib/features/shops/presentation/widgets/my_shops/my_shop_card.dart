import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/shop_labels.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Une boutique dans la liste « Mes boutiques » (maquette 54).
class MyShopCard extends StatelessWidget {
  const MyShopCard({super.key, required this.shop, required this.onTap});

  final Shop shop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final name = shop.name.trim();
    final initial = name.isEmpty ? '' : name.characters.first.toUpperCase();

    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      child: Material(
        color: PsGlass.fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: PsGlass.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              spacing: 14,
              children: [
                SizedBox(
                  width: 52,
                  height: 52,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: PsMediaFrame(
                      gradient: PsBrand.vivid,
                      imageUrl: shop.logoUrl,
                      radius: 0,
                      child: shop.logoUrl != null
                          ? null
                          : Center(
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.bodyStrong.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.myShopsKindLine(shop.kind.label(l10n)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.caption.copyWith(color: p.textSecondary),
                      ),
                    ],
                  ),
                ),
                _StatePill(status: shop.status),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatePill extends StatelessWidget {
  const _StatePill({required this.status});
  final ShopStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = switch (status) {
      ShopStatus.active => l10n.shopStateActive,
      ShopStatus.draft => l10n.shopStateDraft,
      ShopStatus.pendingVerification => l10n.shopStatePending,
      ShopStatus.restricted => l10n.shopStateRestricted,
      ShopStatus.suspended => l10n.shopStateSuspended,
      ShopStatus.closed => l10n.shopStateClosed,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0x66000000),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x24FFFFFF)),
      ),
      child: Text(
        label,
        style: PsText.caption.copyWith(
          fontWeight: FontWeight.w700,
          color: context.ps.textPrimary,
        ),
      ),
    );
  }
}
