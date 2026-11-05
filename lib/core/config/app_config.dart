import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Flavor { dev, staging, prod }

/// Configuration par environnement. Une instance par point d'entrée
/// (main_dev / main_staging / main_prod), injectée dans le ProviderScope.
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.apiBaseUrl,
    this.enableNetworkLogs = false,
  });

  final Flavor flavor;
  final String apiBaseUrl;

  /// Journalise uniquement méthode + URL (jamais en-têtes ni corps :
  /// aucun secret dans les logs, cf. cahier des charges §22.1).
  final bool enableNetworkLogs;

  bool get isProd => flavor == Flavor.prod;

  // TODO(backend): URLs fictives (TLD .invalid) tant que le backend n'est pas choisi.
  static const dev = AppConfig(
    flavor: Flavor.dev,
    apiBaseUrl: 'https://api.dev.playshop.invalid/v1/',
    enableNetworkLogs: true,
  );
  static const staging = AppConfig(
    flavor: Flavor.staging,
    apiBaseUrl: 'https://api.staging.playshop.invalid/v1/',
    enableNetworkLogs: true,
  );
  static const prod = AppConfig(
    flavor: Flavor.prod,
    apiBaseUrl: 'https://api.playshop.invalid/v1/',
  );
}

/// Toujours surchargé dans bootstrap().
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider must be overridden'),
);
