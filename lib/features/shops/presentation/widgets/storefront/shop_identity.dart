import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/shop_labels.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Nom (badge vérifié), type de boutique à droite, description.
class ShopIdentity extends StatelessWidget {
  const ShopIdentity({super.key, required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: Row(
                spacing: 8,
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: Text(
                        shop.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.title.copyWith(
                          fontSize: 24,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  if (shop.verified)
                    PsIcon(
                      PsIconName.verified,
                      size: 20,
                      semanticLabel: l10n.shopVerified,
                    ),
                ],
              ),
            ),
            Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: PsGlass.fill,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: PsGlass.border),
              ),
              child: Text(
                shop.kind.label(l10n),
                style: PsText.secondary.copyWith(
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
            ),
          ],
        ),
        if (shop.description != null)
          Text(
            shop.description!,
            style: PsText.secondary.copyWith(color: p.textSecondary),
          ),
      ],
    );
  }
}
