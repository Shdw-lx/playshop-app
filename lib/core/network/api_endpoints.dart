/// Paths are relative to EnvConfig.apiBaseUrl (which already ends with /v1).
class ApiEndpoints {
  const ApiEndpoints._();

  // Auth
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const refresh = '/auth/refresh';
  static const google = '/auth/google';
  static const logout = '/auth/logout';
  static const forgotPassword = '/auth/forgot-password';

  // Profile
  static const me = '/users/me';

  // Shops (examples, align with the OpenAPI contract when it exists)
  static const shops = '/shops';
  static String shop(String id) => '/shops/$id';
  static String submitShop(String id) => '/shops/$id/submit';
}