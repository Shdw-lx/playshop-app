import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/shop_labels.dart';
import 'package:playshop_app/shared/utils/country_name.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Onglet vide (aucun produit, aucun service, aucun avis pour l'instant).
class ShopEmptyTab extends StatelessWidget {
  const ShopEmptyTab({super.key, required this.icon, required this.message});
  final PsIconName icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 36, 40, 0),
      child: Column(
        spacing: 14,
        children: [
          PsIcon(icon, size: 48, outlined: true),
          Text(
            message,
            textAlign: TextAlign.center,
            style: PsText.body.copyWith(color: context.ps.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Onglet « À propos » : description, activité, localisation, ancienneté.
class ShopAboutTab extends StatelessWidget {
  const ShopAboutTab({super.key, required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final p = context.ps;
    final location = [
      shop.area,
      shop.city,
      if (shop.country != null) countryName(context, shop.country),
    ].whereType<String>().where((s) => s.isNotEmpty).join(', ');

    Widget row(String label, String value) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PsGlass.fill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PsGlass.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(label, style: PsText.caption.copyWith(color: p.textSecondary)),
          Text(value, style: PsText.body.copyWith(color: p.textPrimary)),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        spacing: 10,
        children: [
          if (shop.description != null)
            row(l10n.shopAboutDescription, shop.description!),
          if (shop.category != null)
            row(l10n.shopAboutActivity, shop.category!.label(l10n)),
          if (location.isNotEmpty) row(l10n.shopAboutLocation, location),
          if (shop.createdAt != null)
            row(
              l10n.shopAboutSince,
              DateFormat.yMMMM(locale).format(shop.createdAt!),
            ),
        ],
      ),
    );
  }
}
