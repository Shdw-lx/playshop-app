import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';

enum ShopTab { products, services, posts, reviews, about }

/// Les onglets dépendent du type : pas de « Services » pour une boutique de
/// produits, pas de « Produits » pour une boutique de services.
List<ShopTab> tabsFor(ShopKind kind) => [
  if (kind != ShopKind.services) ShopTab.products,
  if (kind != ShopKind.products) ShopTab.services,
  ShopTab.posts,
  ShopTab.reviews,
  ShopTab.about,
];

extension ShopTabUi on ShopTab {
  String label(AppLocalizations l) => switch (this) {
    ShopTab.products => l.shopTabProducts,
    ShopTab.services => l.shopTabServices,
    ShopTab.posts => l.profilePosts,
    ShopTab.reviews => l.shopTabReviews,
    ShopTab.about => l.shopTabAbout,
  };
}

/// Barre d'onglets : texte + petit repère orange sous l'onglet actif.
class ShopTabBar extends StatelessWidget {
  const ShopTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
  });

  final List<ShopTab> tabs;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 22),
              child: Semantics(
                button: true,
                selected: selected == i,
                label: tabs[i].label(l10n),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onChanged(i),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: ExcludeSemantics(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: PsDurations.panel,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: selected == i
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected == i
                                  ? Colors.white
                                  : PsBrand.fieldHint,
                            ),
                            child: Text(tabs[i].label(l10n)),
                          ),
                          const SizedBox(height: 2),
                          AnimatedOpacity(
                            opacity: selected == i ? 1 : 0,
                            duration: PsDurations.panel,
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              size: 16,
                              color: PsBrand.amber,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
