import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/interests/domain/interest.dart';

/// Met en premier les offres dont la catégorie (« Mode › Robes » → « Mode »)
/// correspond à un intérêt. L'ordre d'origine est gardé dans chaque groupe.
List<Offer> rankByInterests(List<Offer> offers, List<Interest> interests) {
  if (interests.isEmpty) return offers;
  final wanted = {for (final i in interests) _norm(i.name)};

  bool match(Offer o) {
    final root = o.category?.split('›').first;
    return root != null && wanted.contains(_norm(root));
  }

  return [...offers.where(match), ...offers.where((o) => !match(o))];
}

String _norm(String s) => s.trim().toLowerCase();
