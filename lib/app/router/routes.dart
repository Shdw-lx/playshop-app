/// Chemins et noms de routes centralisés.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const feed = '/';
  static const signIn = '/auth/sign-in';
  static const shops = '/shops';
  static const catalog = '/catalog';
  static const services = '/services';
  static const orders = '/orders';
  static const bookings = '/bookings';
  static const payments = '/payments';
  static const loyalty = '/loyalty';
  static const affiliates = '/affiliates';
  static const notifications = '/notifications';
  static const messaging = '/messages';
  static const conversation = '/messages/:id';
  static String conversationPath(String id) => '/messages/$id';
  static const profile = '/profile';
  static const create = '/create';
  static const welcome = '/welcome';
  static const signUp = '/auth/sign-up';
  static const interests = '/interests';
  static const security = '/security';
  static const forgotPassword = '/auth/forgot-password';
  static const profileEdit = '/profile/edit';
  static const favorites = '/profile/favorites';
  static const favoritesViewer = '/favorites/view';
  static const collection = '/collections/:id';
  static String collectionPath(String id) => '/collections/$id';
  static const feedViewer = '/feed/view';
  static String feedViewerPath({String? start}) =>
      start == null ? feedViewer : '$feedViewer?start=$start';
  static String favoritesViewerPath({String? start}) =>
      start == null ? favoritesViewer : '$favoritesViewer?start=$start';
  static const post = '/posts/:id';
  static String postPath(String id) => '/posts/$id';
  static const postsViewer = '/view/:kind/:id';
  static String userPostsPath(String userId, {String? start}) =>
      '/view/user/$userId${start == null ? '' : '?start=$start'}';
  static String shopPostsPath(String shopId, {String? start}) =>
      '/view/shop/$shopId${start == null ? '' : '?start=$start'}';
  static const settings = '/profile/settings';
  static const statuses = '/profile/statuses';
  static const publicProfile = '/u/:username';
  static String publicProfilePath(String username, {String? userId}) =>
      userId == null ? '/u/$username' : '/u/$username?uid=$userId';

  static const permissions = '/permissions';

  // Boutiques : les chemins précis (/shops/new) AVANT le chemin à paramètre
  // (/shops/:id) quand on les déclare dans le routeur.
  static const createShop = '/shops/new';
  static const myShops = '/my-shops';
  static const shop = '/shops/:id';
  static String shopPath(String id) => '/shops/$id';
  static const editShop = '/shops/:id/edit';
  static String editShopPath(String id) => '/shops/$id/edit';

  // Offres : même règle (/offers/new et /offers/mine avant /offers/:id).
  static const newOffer = '/offers/new';
  static const myOffers = '/offers/mine';
  static const offer = '/offers/:id';
  static String offerPath(String id) => '/offers/$id';

  /// Consultation publique sans connexion (cahier §1) : tout ce qui n'est pas
  /// listé ici reste public. Ces routes exigent un compte (actions sociales ou
  /// commerciales protégées). Le serveur revérifie TOUJOURS les droits.
  static const protectedPrefixes = <String>[
    orders,
    bookings,
    payments,
    loyalty,
    affiliates,
    notifications,
    messaging,
    create,
    newOffer,
    myOffers,
    createShop,
    profileEdit,
    statuses,
    favorites,
    permissions,
    collection,
    '/interests',
    security,
  ];
}
