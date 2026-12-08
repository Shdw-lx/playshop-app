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
  static const logoutAll = '/auth/logout-all';

  // Profile
  static const profileMe = '/profiles/me';
  static const profileAvatar = '/profiles/me/avatar';
  static const profileCover = '/profiles/me/cover';
  static const authMe = '/auth/me';
  static const profileInterests = '/profiles/me/interests';

  // Shops
  static const shops = '/shops';
  static const myShops = '/shops/me';
  static const shopCategories = '/shop-categories';
  static String shop(String id) => '/shops/$id';
  static String shopLogo(String id) => '/shops/$id/logo';
  static String shopCover(String id) => '/shops/$id/cover';
  static String shopSubmit(String id) => '/shops/$id/submit';

  // Offres et médias
  static const products = '/products';
  static String product(String id) => '/products/$id';
  static String shopProducts(String shopId) => '/shops/$shopId/products';
  static const discoverOffers = '/discover/offers';

  // Publications
  static const feed = '/feed';
  static const posts = '/posts';
  static String post(String id) => '/posts/$id';
  static String postLike(String id) => '/posts/$id/like';
  static String postSave(String id) => '/posts/$id/save';
  static String postComments(String id) => '/posts/$id/comments';
  static String postComment(String postId, String id) =>
      '/posts/$postId/comments/$id';

  static String userPosts(String userId) => '/users/$userId/posts';
  static String shopPosts(String shopId) => '/shops/$shopId/posts';

  static String profileByUsername(String username) => '/profiles/$username';
  static const usernameAvailable = '/profiles/username-available';

  // Favoris et collections
  static const favorites = '/favorites';
  static String productFavorite(String id) => '/products/$id/favorite';
  static const collections = '/collections';
  static String collection(String id) => '/collections/$id';
  static String collectionItems(String id) => '/collections/$id/items';
  static String collectionItem(String id, String type, String itemId) =>
      '/collections/$id/items/$type/$itemId';
}
