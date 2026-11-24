import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/data/sign_out_provider.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_details.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_header.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_posts.dart';
import 'package:playshop_app/features/shops/presentation/open_my_shops.dart';
import 'package:playshop_app/shared/widgets/ps_shortcut_row.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_guest_view.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';

/// Onglet « Profil » : visiteur => invitation à se connecter ;
/// connecté => son profil (bannière, avatar, compteurs, publications).
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    return switch (session) {
      SessionStatus.signedIn => const _SignedInProfile(),
      SessionStatus.signedOut => const ProfileGuestView(),
      SessionStatus.unknown => const Scaffold(
        backgroundColor: PsBrand.welcomeBackgroundMid,
      ),
    };
  }
}

void _soon(BuildContext context) {
  PsToast.info(context, AppLocalizations.of(context).commonComingSoon);
}

void _goBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.feed);
  }
}

class _SignedInProfile extends ConsumerStatefulWidget {
  const _SignedInProfile();

  @override
  ConsumerState<_SignedInProfile> createState() => _SignedInProfileState();
}

class _SignedInProfileState extends ConsumerState<_SignedInProfile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  int _tab = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _wave.stop();
    } else if (!_wave.isAnimating) {
      _wave.repeat();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  Future<void> _onMenu(ProfileMenuAction action) async {
    switch (action) {
      case ProfileMenuAction.settings:
        context.push(AppRoutes.settings);
      case ProfileMenuAction.signOut:
        await ref.read(signOutProvider)();
    }
  }

  void _edit() => context.push(AppRoutes.profileEdit);

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(myProfileProvider);
    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: profile.when(
        data: _content,
        loading: () => _content(null),
        error: (_, _) =>
            ProfileErrorView(onRetry: () => ref.invalidate(myProfileProvider)),
      ),
    );
  }

  Widget _content(UserProfile? profile) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ProfileHeader(
            wave: _wave,
            profile: profile,
            onBack: () => _goBack(context),
            onShare: () => _soon(context),
            onEditProfile: _edit,
            onMenu: _onMenu,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileIdentity(profile: profile, onEdit: _edit),
                const SizedBox(height: 18),
                ProfileStats(
                  profile: profile,
                  locale: locale,
                  onTap: () => _soon(context),
                ),
                const SizedBox(height: 12),
                ProfileRoleChips(
                  profile: profile,
                  onTap: () => context.push(AppRoutes.statuses),
                  onMyShops: () => openMyShops(context),
                ),
                const SizedBox(height: 12),
                PsShortcutRow(
                  icon: Icons.sell_outlined,
                  title: l10n.profileMyCatalog,
                  subtitle: l10n.profileMyCatalogSub,
                  onTap: () => context.push(AppRoutes.myOffers),
                ),
                const SizedBox(height: 18),
                ProfileTabs(
                  selected: _tab,
                  onChanged: (index) => setState(() => _tab = index),
                  labels: [l10n.profilePosts, l10n.profileTabAbout],
                ),
              ],
            ),
          ),
        ),
        if (_tab == 0)
          ProfilePostsSlivers(
            userId: profile?.id,
            onPostTap: (post) {
              final uid = profile?.id;
              if (uid != null) {
                context.push(AppRoutes.userPostsPath(uid, start: post.id));
              }
            },
            onRetry: () => ref.invalidate(userPostsProvider),
          )
        else
          SliverToBoxAdapter(
            child: ProfileAbout(
              profile: profile,
              locale: locale,
              onEdit: _edit,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }
}
