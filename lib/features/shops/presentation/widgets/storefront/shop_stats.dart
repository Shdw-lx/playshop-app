import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/utils/count_format.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Offres, abonnés, note. Une note absente s'affiche « — » (pas d'avis).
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
      spacing: 10,
      children: [
        _StatCard(
          value: formatCount(offers ?? shop.offerCount, locale: locale),
          label: l10n.shopStatOffers,
        ),
        _StatCard(
          value: formatCount(shop.followerCount, locale: locale),
          label: l10n.shopStatFollowers,
        ),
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
    final p = context.ps;
    return Expanded(
      child: Semantics(
        label: '$value $label',
        child: ExcludeSemantics(
          child: Container(
            height: 58,
            decoration: BoxDecoration(
              color: PsGlass.fill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PsGlass.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 4,
                  children: [
                    Text(
                      value,
                      style: PsText.section.copyWith(
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    if (star) const PsIcon(PsIconName.star, size: 14),
                  ],
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PsText.caption.copyWith(
                    fontSize: 11,
                    color: p.textSecondary,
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
