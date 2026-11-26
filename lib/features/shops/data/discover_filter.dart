import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';

/// Filtres de la maquette 34, appliqués à la liste reçue.
class DiscoverFilter {
  const DiscoverFilter({
    this.minPrice,
    this.maxPrice,
    this.onlyAvailable = false,
    this.category,
  });

  final int? minPrice;
  final int? maxPrice;
  final bool onlyAvailable;

  /// Premier niveau de la catégorie (« Mode » pour « Mode › Robes »).
  final String? category;

  bool get isActive =>
      minPrice != null || maxPrice != null || onlyAvailable || category != null;

  /// « Mode › Robes » → « Mode ».
  static String? rootCategory(String? full) {
    final root = full?.split('›').first.trim();
    return (root == null || root.isEmpty) ? null : root;
  }

  DiscoverFilter withPrice(int? min, int? max) => DiscoverFilter(
    minPrice: min,
    maxPrice: max,
    onlyAvailable: onlyAvailable,
    category: category,
  );

  DiscoverFilter withAvailable(bool value) => DiscoverFilter(
    minPrice: minPrice,
    maxPrice: maxPrice,
    onlyAvailable: value,
    category: category,
  );

  DiscoverFilter withCategory(String? value) => DiscoverFilter(
    minPrice: minPrice,
    maxPrice: maxPrice,
    onlyAvailable: onlyAvailable,
    category: value,
  );

  List<Offer> apply(List<Offer> offers) => offers.where((o) {
    if (minPrice != null && o.price < minPrice!) return false;
    if (maxPrice != null && o.price > maxPrice!) return false;
    if (onlyAvailable && o.status != OfferStatus.available) return false;
    if (category != null && rootCategory(o.category) != category) return false;
    return true;
  }).toList();
}

class DiscoverFilterNotifier extends Notifier<DiscoverFilter> {
  @override
  DiscoverFilter build() => const DiscoverFilter();

  void set(DiscoverFilter filter) => state = filter;
}

final discoverFilterProvider =
    NotifierProvider<DiscoverFilterNotifier, DiscoverFilter>(
      DiscoverFilterNotifier.new,
    );
