import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Drapeaux de fonctionnalités. Valeurs par défaut = règles du cahier des charges :
/// aucun paiement / wallet réel tant que le PSP et les obligations du marché
/// ne sont pas formellement validés (§7, §8 du cahier).
class FeatureFlags {
  const FeatureFlags({
    this.realPayments = false,
    this.wallet = false,
    this.sponsoredAds = false,
  });

  final bool realPayments;
  final bool wallet;
  final bool sponsoredAds;
}

final featureFlagsProvider = Provider<FeatureFlags>(
  (ref) => const FeatureFlags(),
);
