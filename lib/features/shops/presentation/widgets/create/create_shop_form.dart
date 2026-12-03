import 'package:flutter/material.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/utils/country_name.dart';

/// Tout ce que l'utilisateur saisit pour créer sa boutique, avec de quoi le
/// garder (brouillon) et le reprendre.
class CreateShopForm {
  final detailsKey = GlobalKey<FormState>();
  final placeKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final description = TextEditingController();
  final city = TextEditingController();
  final area = TextEditingController();
  final country = TextEditingController();

  int step = 0;
  ShopKind kind = ShopKind.mixed;
  ShopCategory? category;

  /// Code ISO du pays choisi dans la liste (« CM »).
  String? countryCode;

  List<TextEditingController> get _typed => [name, description, city, area];

  /// Y a-t-il quelque chose à garder (texte saisi, catégorie, étape avancée) ?
  bool get hasProgress =>
      step > 0 ||
      category != null ||
      _typed.any((c) => c.text.trim().isNotEmpty);

  /// Repart de zéro (le brouillon enregistré est effacé par l'écran).
  void reset() {
    for (final c in [..._typed, country]) {
      c.clear();
    }
    step = 0;
    kind = ShopKind.mixed;
    category = null;
    countryCode = null;
  }

  /// `listener` est appelé à chaque frappe (pour sauvegarder le brouillon).
  void addListener(VoidCallback listener) {
    for (final c in _typed) {
      c.addListener(listener);
    }
  }

  void dispose() {
    for (final c in [..._typed, country]) {
      c.dispose();
    }
  }

  void restore(Map<String, dynamic> d, int steps) {
    step = ((d['step'] as int?) ?? 0).clamp(0, steps - 1);
    kind = ShopKind.values.asNameMap()[d['kind']] ?? kind;
    name.text = (d['name'] as String?) ?? '';
    description.text = (d['description'] as String?) ?? '';
    city.text = (d['city'] as String?) ?? '';
    area.text = (d['area'] as String?) ?? '';
    country.text = (d['countryName'] as String?) ?? '';
    countryCode = d['countryCode'] as String?;
    final c = d['category'];
    if (c is Map<String, dynamic>) {
      category = ShopCategory(
        id: c['id'] as String,
        name: c['name'] as String,
        slug: c['slug'] as String,
      );
    }
  }

  /// Modification : préremplit avec les valeurs actuelles de la boutique.
  void fillFrom(Shop shop, BuildContext context) {
    name.text = shop.name;
    description.text = shop.description ?? '';
    city.text = shop.city ?? '';
    area.text = shop.area ?? '';
    category = shop.category;
    // Un ancien pays tapé à la main n'est pas un code : on le fait rechoisir.
    final code = shop.country;
    if (code != null && code.length == 2) {
      countryCode = code.toUpperCase();
      country.text = countryName(context, code);
    }
  }

  Map<String, dynamic> toJson() => {
    'step': step,
    'kind': kind.name,
    'name': name.text,
    'description': description.text,
    'city': city.text,
    'area': area.text,
    'countryName': country.text,
    'countryCode': countryCode,
    if (category != null)
      'category': {
        'id': category!.id,
        'name': category!.name,
        'slug': category!.slug,
      },
  };

  /// À n'appeler que si une catégorie est choisie (vérifié à l'étape 2).
  ShopDraft toDraft() => ShopDraft(
    kind: kind,
    name: name.text,
    city: city.text,
    country: countryCode ?? '',
    category: category!,
    description: description.text,
    area: area.text,
  );
}
