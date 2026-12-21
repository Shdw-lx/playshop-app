enum AppEnv { dev, staging, prod }

class EnvConfig {
  const EnvConfig._();

  static const _envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const googleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');

  static AppEnv get env => switch (_envName) {
    'prod' => AppEnv.prod,
    'staging' => AppEnv.staging,
    _ => AppEnv.dev,
  };

  static bool get isProd => env == AppEnv.prod;
  static bool get isDev => env == AppEnv.dev;

  /// Call first thing in bootstrap().
  static void assertValid() {
    assert(
      _apiBaseUrl.isNotEmpty,
      'API_BASE_URL is empty. Run with --dart-define-from-file=env/dev.json',
    );
  }
}
