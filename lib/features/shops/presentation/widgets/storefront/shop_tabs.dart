import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/widgets/ps_sliding_tabs.dart';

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

/// Barre d'onglets de la vitrine (pastille qui glisse).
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
    return PsSlidingTabs(
      labels: [for (final t in tabs) t.label(l10n)],
      selected: selected,
      onChanged: onChanged,
    );
  }
}
