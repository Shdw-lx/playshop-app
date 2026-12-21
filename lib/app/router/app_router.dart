import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/router/app_shell.dart';
import 'package:playshop_app/app/router/guards.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/affiliates/presentation/pages/affiliates_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/public_profile_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/statuses_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/edit_profile_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/profile_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:playshop_app/features/bookings/presentation/pages/bookings_page.dart';
import 'package:playshop_app/features/catalog/presentation/pages/catalog_page.dart';
import 'package:playshop_app/features/catalog/presentation/screens/my_offers_screen.dart';
import 'package:playshop_app/features/catalog/presentation/screens/new_offer_screen.dart';
import 'package:playshop_app/features/catalog/presentation/screens/offer_screen.dart';
import 'package:playshop_app/features/favorites/presentation/pages/collection_page.dart';
import 'package:playshop_app/features/favorites/presentation/pages/favorite_posts_viewer_page.dart';
import 'package:playshop_app/features/favorites/presentation/pages/favorites_page.dart';
import 'package:playshop_app/features/feed/domain/post_source.dart';
import 'package:playshop_app/features/feed/presentation/pages/feed_viewer_page.dart';
import 'package:playshop_app/features/feed/presentation/pages/post_detail_page.dart';
import 'package:playshop_app/features/feed/presentation/pages/posts_viewer_page.dart';
import 'package:playshop_app/features/interests/presentation/pages/interests_page.dart';
import 'package:playshop_app/features/loyalty/presentation/pages/loyalty_page.dart';
import 'package:playshop_app/features/messaging/presentation/pages/conversation_page.dart';
import 'package:playshop_app/features/messaging/presentation/pages/messaging_page.dart';
import 'package:playshop_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/splash_page.dart';
import 'package:playshop_app/features/orders/presentation/pages/orders_page.dart';
import 'package:playshop_app/features/payments/presentation/pages/payments_page.dart';
import 'package:playshop_app/features/permissions/presentation/pages/permissions_page.dart';
import 'package:playshop_app/features/services/presentation/pages/services_page.dart';
import 'package:playshop_app/features/shops/presentation/screens/discover_screen.dart';
import 'package:playshop_app/features/shops/presentation/screens/create_shop_screen.dart';
import 'package:playshop_app/features/shops/presentation/screens/edit_shop_screen.dart';
import 'package:playshop_app/features/shops/presentation/screens/my_shops_screen.dart';
import 'package:playshop_app/features/shops/presentation/screens/shop_screen.dart';
import 'package:playshop_app/features/feed/presentation/screens/feed_screen.dart';
import 'package:playshop_app/features/feed/presentation/screens/create_post_screen.dart';
import 'package:playshop_app/features/auth/presentation/pages/settings_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/security_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-evaluate redirects when the session changes.
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(
      session: ref.read(sessionControllerProvider),
      location: state.uri,
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.feed,
                builder: (_, _) => const FeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.shops,
                builder: (_, _) => const DiscoverScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messaging,
                builder: (_, _) => const MessagingPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfilePage(),
                routes: [
                  GoRoute(
                    path: 'settings',
                    builder: (_, _) => const SettingsPage(),
                  ),
                  GoRoute(
                    path: 'edit',
                    builder: (_, _) => const EditProfilePage(),
                  ),
                  GoRoute(
                    path: 'favorites',
                    builder: (_, _) => const FavoritesPage(),
                  ),
                  GoRoute(
                    path: 'statuses',
                    builder: (_, _) => const StatusesPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: AppRoutes.signIn, builder: (_, _) => const SignInPage()),
      GoRoute(path: AppRoutes.catalog, builder: (_, _) => const CatalogPage()),
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: AppRoutes.welcome, builder: (_, _) => const WelcomePage()),
      GoRoute(path: AppRoutes.signUp, builder: (_, _) => const SignUpPage()),
      GoRoute(
        path: AppRoutes.services,
        builder: (_, _) => const ServicesPage(),
      ),
      GoRoute(path: AppRoutes.orders, builder: (_, _) => const OrdersPage()),
      GoRoute(
        path: AppRoutes.bookings,
        builder: (_, _) => const BookingsPage(),
      ),
      GoRoute(
        path: AppRoutes.payments,
        builder: (_, _) => const PaymentsPage(),
      ),
      GoRoute(path: AppRoutes.loyalty, builder: (_, _) => const LoyaltyPage()),
      GoRoute(
        path: AppRoutes.affiliates,
        builder: (_, _) => const AffiliatesPage(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, _) => const NotificationsPage(),
      ),
      GoRoute(
        path: AppRoutes.create,
        builder: (_, _) => const CreatePostScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.favoritesViewer,
        builder: (_, state) => FavoritePostsViewerPage(
          initialId: state.uri.queryParameters['start'],
        ),
      ),
      GoRoute(
        path: AppRoutes.collection,
        builder: (_, state) =>
            CollectionPage(collectionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.feedViewer,
        builder: (_, state) =>
            FeedViewerPage(initialId: state.uri.queryParameters['start']),
      ),
      GoRoute(
        path: AppRoutes.conversation,
        builder: (_, state) =>
            ConversationPage(conversationId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.post,
        builder: (context, state) =>
            PostDetailPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.postsViewer,
        builder: (_, state) => PostsViewerPage(
          source: PostSource.fromPath(
            state.pathParameters['kind'],
            state.pathParameters['id']!,
          ),
          initialId: state.uri.queryParameters['start'],
        ),
      ),
      GoRoute(
        path: AppRoutes.security,
        builder: (_, _) => const SecurityPage(),
      ),
      GoRoute(
        path: AppRoutes.permissions,
        builder: (_, _) => const PermissionsPage(),
      ),
      // Boutiques : le chemin précis (/shops/new) AVANT celui à paramètre.
      GoRoute(
        path: AppRoutes.interests,
        builder: (_, state) => InterestsPage(
          onboarding: state.uri.queryParameters['first'] == '1',
        ),
      ),
      GoRoute(
        path: AppRoutes.createShop,
        builder: (_, _) => const CreateShopScreen(),
      ),
      GoRoute(
        path: AppRoutes.myShops,
        builder: (_, _) => const MyShopsScreen(),
      ),
      GoRoute(
        path: AppRoutes.shop,
        builder: (_, state) => ShopScreen(shopId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.editShop,
        builder: (context, state) =>
            EditShopScreen(shopId: state.pathParameters['id']!),
      ),
      // Offres : /offers/new et /offers/mine AVANT /offers/:id, sinon
      // « mine » serait pris pour l'identifiant d'une offre.
      GoRoute(
        path: AppRoutes.newOffer,
        builder: (_, _) => const NewOfferScreen(),
      ),
      GoRoute(
        path: AppRoutes.publicProfile,
        builder: (_, state) => PublicProfilePage(
          username: state.pathParameters['username']!,
          userId: state.uri.queryParameters['uid'],
        ),
      ),
      GoRoute(
        path: AppRoutes.myOffers,
        builder: (_, _) => const MyOffersScreen(),
      ),
      GoRoute(
        path: AppRoutes.offer,
        builder: (_, state) => OfferScreen(
          id: state.pathParameters['id']!,
          ids: (state.extra as List<String>?) ?? const [],
        ),
      ),
    ],
  );
});
