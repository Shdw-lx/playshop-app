import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/router/bottom_nav_bar.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/router/side_nav_pill.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';
import 'package:playshop_app/features/messaging/data/messaging_providers.dart';

/// Coque de navigation : barre du bas sur téléphone, pastille flottante sur
/// tablette et ordinateur. Masquée sur les pages secondaires.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Seules pages où la navigation est visible.
  static const _withNav = {
    AppRoutes.feed,
    AppRoutes.shops,
    AppRoutes.messaging,
    AppRoutes.profile,
    AppRoutes.settings,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ScreenSize.of(context);
    final current = navigationShell.currentIndex;
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    final path = GoRouterState.of(context).uri.path;
    final showNav = _withNav.contains(path);

    void select(int i) =>
        navigationShell.goBranch(i, initialLocation: i == current);
    void create() => context.push(AppRoutes.create);

    if (size.hasTwoPanes) {
      return Scaffold(
        body: Stack(
          children: [
            navigationShell,
            if (showNav)
              SideNavPill(
                current: current,
                unread: unread,
                onSelect: select,
                onCreate: create,
              ),
          ],
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: showNav
          ? BottomNavBar(
              current: current,
              unread: unread,
              onSelect: select,
              onCreate: create,
            )
          : null,
    );
  }
}
