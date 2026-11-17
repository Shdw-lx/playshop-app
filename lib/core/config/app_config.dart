import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Flavor { dev, staging, prod }

class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.apiBaseUrl,
    this.enableNetworkLogs = false,
  });

  final Flavor flavor;
  final String apiBaseUrl;
  final bool enableNetworkLogs;

  bool get isProd => flavor == Flavor.prod;

  /// Sur l'émulateur Android, "localhost" désigne l'émulateur lui-même :
  /// 10.0.2.2 pointe vers la machine hôte. Sans effet sur web/iOS/prod.
  String get resolvedApiBaseUrl {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return apiBaseUrl;
    }
    return apiBaseUrl
        .replaceFirst('://localhost', '://10.0.2.2')
        .replaceFirst('://127.0.0.1', '://10.0.2.2');
  }

  // Valeur par défaut = backend Spring local ; surchargeable via
  // --dart-define-from-file=env/dev.json (clé API_BASE_URL).
  static const dev = AppConfig(
    flavor: Flavor.dev,
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8080/v1/',
    ),
    enableNetworkLogs: true,
  );
  static const staging = AppConfig(
    flavor: Flavor.staging,
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.staging.playshop.invalid/v1/',
    ),
    enableNetworkLogs: true,
  );
  static const prod = AppConfig(
    flavor: Flavor.prod,
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.playshop.invalid/v1/',
    ),
  );
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider must be overridden'),
);

/// --dart-define=USE_FAKE_API=true : travailler sans le backend.
const kUseFakeApi = bool.fromEnvironment('USE_FAKE_API');
