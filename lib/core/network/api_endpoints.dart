class ApiEndpoints {
  const ApiEndpoints._();

  // Auth
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const refresh = '/auth/refresh';
  static const google = '/auth/google';
  static const logout = '/auth/logout';
  static const logoutAll = '/auth/logout-all';
  static const forgotPassword = '/auth/forgot-password'; // not on the backend yet

  // Profile
  static const me = '/profiles/me';
  static const meAvatar = '/profiles/me/avatar';
  static const meCover = '/profiles/me/cover';
  static const usernameAvailable = '/profiles/username-available';
  static String publicProfile(String username) => '/profiles/$username';

  // Shops (examples, align with the OpenAPI contract when it exists)
  static const shops = '/shops';
  static String shop(String id) => '/shops/$id';
  static String submitShop(String id) => '/shops/$id/submit';
}