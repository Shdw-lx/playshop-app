import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/router/guards.dart';

/// Page à ouvrir après une connexion ou une inscription réussie.
/// À lire AVANT les `await` : le contexte peut disparaître ensuite.
String afterAuthTarget(BuildContext context) =>
    safeFromPath(GoRouterState.of(context).uri.queryParameters['from']);
