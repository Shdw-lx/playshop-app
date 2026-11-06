import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/router/app_shell.dart';
import 'package:playshop_app/app/router/guards.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/affiliates/presentation/pages/affiliates_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/profile_page.dart';
import 'package:playshop_app/features/bookings/presentation/pages/bookings_page.dart';
import 'package:playshop_app/features/catalog/presentation/pages/catalog_page.dart';
import 'package:playshop_app/features/feed/presentation/pages/feed_page.dart';
import 'package:playshop_app/features/loyalty/presentation/pages/loyalty_page.dart';
import 'package:playshop_app/features/messaging/presentation/pages/messaging_page.dart';
import 'package:playshop_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:playshop_app/features/orders/presentation/pages/orders_page.dart';
import 'package:playshop_app/features/payments/presentation/pages/payments_page.dart';
import 'package:playshop_app/features/services/presentation/pages/services_page.dart';
import 'package:playshop_app/features/shops/presentation/pages/shops_page.dart';
import 'package:playshop_app/features/feed/presentation/pages/create_post_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/splash_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/sign_up_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:playshop_app/features/auth/presentation/pages/edit_profile_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Réévalue les redirections quand la session change.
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
      // Onglets principaux (barre du bas).
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.feed,
                builder: (_, _) => const FeedPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.shops,
                builder: (_, _) => const ShopsPage(),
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
              ),
            ],
          ),
        ],
      ),
      // Écrans plein écran, hors barre du bas.
      GoRoute(path: AppRoutes.signIn, builder: (_, _) => SignInPage()),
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
        builder: (_, _) => const CreatePostPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.profileEdit,
        builder: (_, _) => const EditProfilePage(),
      ),
    ],
  );
});
