import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Carte d'un univers : icône, nom, et état « Sélectionné » lumineux.
class InterestCard extends StatelessWidget {
  const InterestCard({
    super.key,
    required this.category,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final ShopCategory category;

  /// Position dans la liste : choisit la couleur d'ambiance de la carte.
  final int index;
  final bool selected;
  final VoidCallback onTap;

  static const _accents = [
    PsBrand.violet,
    PsBrand.link,
    Color(0xFFEC4899),
    Color(0xFF6366F1),
  ];

  /// À remplacer par les illustrations de la maquette quand elles existent.
  static PsIconName iconFor(ShopCategory c) {
    final k = '${c.slug} ${c.name}'.toLowerCase();
    if (k.contains('fashion') || k.contains('mode')) return PsIconName.shirt;
    if (k.contains('tech')) return PsIconName.phone;
    if (k.contains('beauty') || k.contains('beaut')) return PsIconName.beauty;
    if (k.contains('home') || k.contains('maison')) return PsIconName.home;
    if (k.contains('gam') || k.contains('jeu')) return PsIconName.video;
    if (k.contains('food') || k.contains('resto')) return PsIconName.marketBag;
    return PsIconName.gift;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = _accents[index % _accents.length];
    final radius = BorderRadius.circular(24);

    return Semantics(
      button: true,
      selected: selected,
      label: category.name,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 128,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: selected ? .38 : .16),
                  const Color(0xFF0D0A30),
                ],
              ),
              border: Border.all(
                color: selected ? accent : PsBrand.fieldBorder,
                width: selected ? 2 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: accent.withValues(alpha: .45),
                        blurRadius: 18,
                      ),
                    ]
                  : const [],
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 14,
                  top: 12,
                  child: PsIcon(iconFor(category), size: 46),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: selected
                      ? _Tag(label: l10n.interestsSelectedTag)
                      : const _Ring(),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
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

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: PsBrand.vivid,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          const Icon(Icons.check_rounded, size: 14, color: Colors.white),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: .35)),
      ),
    );
  }
}
