import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_details.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_header.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_posts.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/shared/widgets/ps_auth_background.dart';
import 'package:playshop_app/shared/widgets/ps_brand_header.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/presentation/open_my_shops.dart';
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
      SessionStatus.signedOut => const _GuestProfile(),
      SessionStatus.unknown => const Scaffold(
        backgroundColor: PsBrand.welcomeBackgroundMid,
      ),
    };
  }
}

void _soon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).commonComingSoon)),
    );
}

void _goBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.feed);
  }
}

class _GuestProfile extends StatelessWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String withFrom(String path) => Uri(
      path: path,
      queryParameters: {'from': AppRoutes.profile},
    ).toString();

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsAuthBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 8,
                left: 12,
                child: AuthBackButton(label: l10n.actionGoBack),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: PsBrandHeader(logoHeight: 84)),
                        const SizedBox(height: 28),
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.profileGuestTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.profileGuestBody,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            height: 1.45,
                            color: PsBrand.bodyText,
                          ),
                        ),
                        const SizedBox(height: 28),
                        PsGradientButton(
                          label: l10n.authSignInSubmit,
                          onPressed: () =>
                              context.push(withFrom(AppRoutes.signIn)),
                          expanded: true,
                          gradient: PsBrand.vivid,
                          pill: true,
                          trailingIcon: Icons.arrow_forward_rounded,
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: AuthLink(
                            label: l10n.actionCreateAccount,
                            onPressed: () =>
                                context.push(withFrom(AppRoutes.signUp)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
        _soon(context);
      case ProfileMenuAction.signOut:
        await ref.read(profileLocalStoreProvider).clear();
        await ref.read(shopLocalStoreProvider).clear();
        await ref.read(sessionControllerProvider.notifier).signOut();
        await ref.read(feedLocalStoreProvider).clear();
        ref.invalidate(feedControllerProvider);
        await ref.read(offerLocalStoreProvider).clear();
        ref.invalidate(offersProvider);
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
            onEditPhoto: () => _soon(context),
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
            onPostTap: () => _soon(context),
            onRetry: () => ref.invalidate(myPostsProvider),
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
