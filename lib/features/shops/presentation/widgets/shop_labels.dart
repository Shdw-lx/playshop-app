import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

extension ShopKindUi on ShopKind {
  /// Nom du fichier d'icône (voir PsIcon).
  PsIconName get iconName => switch (this) {
    ShopKind.products => PsIconName.package,
    ShopKind.services => PsIconName.briefcase,
    ShopKind.mixed => PsIconName.gem,
  };

  String label(AppLocalizations l) => switch (this) {
    ShopKind.products => l.shopKindProducts,
    ShopKind.services => l.shopKindServices,
    ShopKind.mixed => l.shopKindMixed,
  };

  String description(AppLocalizations l) => switch (this) {
    ShopKind.products => l.shopKindProductsDesc,
    ShopKind.services => l.shopKindServicesDesc,
    ShopKind.mixed => l.shopKindMixedDesc,
  };
}

extension ShopCategoryUi on ShopCategory {
  /// Nom traduit d'après le slug ; une catégorie inconnue garde le nom
  /// envoyé par le serveur.
  String label(AppLocalizations l) => switch (slug) {
    'fashion' => l.shopCategoryFashion,
    'tech' => l.shopCategoryTech,
    'beauty' => l.shopCategoryBeauty,
    'home' => l.shopCategoryHome,
    'other' => l.shopCategoryOther,
    _ => name,
  };
}
