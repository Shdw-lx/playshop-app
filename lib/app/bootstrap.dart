import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/app.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/core/storage/display_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Initialisation commune aux trois flavors : zone d'erreurs, ProviderScope,
/// injection de la configuration.
Future<void> bootstrap(AppConfig config) async {
  await runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      _report(details.exception, details.stack, config);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      _report(error, stack, config);
      return true;
    };

    final prefs = await SharedPreferences.getInstance();

    runApp(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const PlayShopApp(),
        retry: (count, error) {
          if (error is DioException && error.response == null && count < 3) {
            return Duration(seconds: 1 << count);
          }
          return null;
        },
      ),
    );
  }, (error, stack) => _report(error, stack, config));
}

void _report(Object error, StackTrace? stack, AppConfig config) {
  // TODO(monitoring): brancher l'outil de crash reporting une fois choisi.
  // Ne jamais y envoyer jetons, codes de retrait, documents ou données financières.
  if (!config.isProd) debugPrint('Unhandled error: $error\n$stack');
}
