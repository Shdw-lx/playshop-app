import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';

/// « Mes boutiques » : crée la première boutique, ou ouvre la vitrine.
/// (Avec plusieurs boutiques, une liste viendra ; pour l'instant la première.)
Future<void> openMyShops(BuildContext context) async {
  final router = GoRouter.of(context);
  final shops = await ProviderScope.containerOf(context)
      .read(myShopsProvider.future);
  if (shops.isEmpty) {
    router.push(AppRoutes.createShop);
  } else {
    router.push(AppRoutes.shopPath(shops.first.id));
  }
}
