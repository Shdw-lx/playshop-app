class AppConstants {
  const AppConstants._();

  // Network
  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 20);
  static const sendTimeout = Duration(seconds: 20);

  // Headers
  static const headerIdempotencyKey = 'Idempotency-Key';
  static const headerRequestId = 'X-Request-Id';
  static const headerLanguage = 'Accept-Language';

  // Dio request flags (RequestOptions.extra)
  static const extraAuth = 'auth'; // false = public endpoint, no bearer
  static const extraIdempotent = 'idempotent'; // true = send Idempotency-Key
  static const extraRetried = 'retried';

  // Secure storage keys
  static const keyAccessToken = 'ps_access_token';
  static const keyRefreshToken = 'ps_refresh_token';

  // Locales
  static const supportedLocales = ['fr', 'en'];
  static const defaultLocale = 'fr';
}
