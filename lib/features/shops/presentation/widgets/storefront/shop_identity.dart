import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/shop_labels.dart';
import 'package:playshop_app/shared/utils/count_format.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Nom (avec badge vérifié), type, lieu, description.
class ShopIdentity extends StatelessWidget {
  const ShopIdentity({super.key, required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final place = [shop.city, shop.country].whereType<String>().join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  shop.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (shop.verified) ...[
              const SizedBox(width: 8),
              PsIcon(
                PsIconName.verified,
                size: 22,
                semanticLabel: l10n.shopVerified,
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _Chip(label: shop.kind.label(l10n)),
            if (place.isNotEmpty) _Chip(label: place, subtle: true),
          ],
        ),
        if (shop.description != null) ...[
          const SizedBox(height: 12),
          Text(
            shop.description!,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: PsBrand.bodyText,
            ),
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.subtle = false});
  final String label;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: PsBrand.fieldBorder),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: subtle ? PsBrand.fieldHint : Colors.white,
        ),
      ),
    );
  }
}

/// Abonnés, offres, note. Une note absente s'affiche « — » (pas d'avis).
class ShopStats extends StatelessWidget {
  const ShopStats({super.key, required this.shop, this.offers});
  final Shop shop;

  /// Nombre d'offres réellement chargées ; à défaut, celui du serveur.
  final int? offers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final rating = shop.rating;

    return Row(
      children: [
        _StatCard(
          value: formatCount(shop.followerCount, locale: locale),
          label: l10n.shopStatFollowers,
        ),
        const SizedBox(width: 10),
        _StatCard(
          value: formatCount(offers ?? shop.offerCount, locale: locale),
          label: l10n.shopStatOffers,
        ),
        const SizedBox(width: 10),
        _StatCard(
          value: rating == null ? '—' : rating.toStringAsFixed(1),
          label: l10n.shopStatRating,
          star: rating != null,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    this.star = false,
  });
  final String value;
  final String label;
  final bool star;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        label: '$value $label',
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: PsBrand.fieldFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PsBrand.fieldBorder),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    if (star) ...[
                      const SizedBox(width: 4),
                      const PsIcon(PsIconName.star, size: 16),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: PsBrand.fieldHint,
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
