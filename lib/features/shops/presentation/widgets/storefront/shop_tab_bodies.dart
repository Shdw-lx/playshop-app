import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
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
        children: [
          PsIcon(icon, size: 48, outlined: true),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: PsBrand.bodyText),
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
    final location = [
      shop.area,
      shop.city,
      if (shop.country != null) countryName(context, shop.country),
    ].whereType<String>().where((s) => s.isNotEmpty).join(', ');

    Widget row(String label, String value) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PsBrand.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: PsBrand.fieldHint),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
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
