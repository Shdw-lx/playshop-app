import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile_avatar.dart';
import 'package:playshop_app/shared/utils/count_format.dart';
import 'package:playshop_app/shared/widgets/ps_auth_background.dart';
import 'package:playshop_app/shared/widgets/ps_brand_header.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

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

// ───────────────────────── Visiteur ─────────────────────────

class _GuestProfile extends StatelessWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Après la connexion, on revient sur le profil.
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

// ───────────────────────── Connecté ─────────────────────────

enum _Menu { settings, signOut }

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

  Future<void> _onMenu(_Menu m) async {
    switch (m) {
      case _Menu.settings:
        _soon(context);
      case _Menu.signOut:
        // On efface aussi le profil gardé sur l'appareil.
        await ref.read(profileLocalStoreProvider).clear();
        await ref.read(sessionControllerProvider.notifier).signOut();
    }
  }

  void _edit() => context.push(AppRoutes.profileEdit);

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(myProfileProvider);
    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: async.when(
        data: (p) => _content(context, p),
        loading: () => _content(context, null),
        error: (_, _) =>
            _ErrorView(onRetry: () => ref.invalidate(myProfileProvider)),
      ),
    );
  }

  Widget _content(BuildContext context, UserProfile? p) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _Header(
            wave: _wave,
            profile: p,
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
                _Identity(profile: p, onEdit: _edit),
                const SizedBox(height: 18),
                _Stats(profile: p, locale: locale),
                const SizedBox(height: 12),
                _RoleChips(profile: p),
                const SizedBox(height: 18),
                _Tabs(
                  selected: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                  labels: [l10n.profilePosts, l10n.profileTabAbout],
                ),
              ],
            ),
          ),
        ),
        if (_tab == 0)
          ..._postsSlivers(context)
        else
          SliverToBoxAdapter(
            child: _About(profile: p, locale: locale, onEdit: _edit),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }

  List<Widget> _postsSlivers(BuildContext context) {
    final posts = ref.watch(myPostsProvider);

    Widget grid(int n, Widget Function(int) build) => SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((_, i) => build(i), childCount: n),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.75,
        ),
      ),
    );

    return posts.when(
      // Chargement : les vignettes montrent déjà l'animation de grillage.
      loading: () => [grid(6, (i) => _PostTile(index: i))],
      error: (_, _) => [
        SliverToBoxAdapter(
          child: _ErrorView(
            compact: true,
            onRetry: () => ref.invalidate(myPostsProvider),
          ),
        ),
      ],
      data: (list) => list.isEmpty
          ? [const SliverToBoxAdapter(child: _EmptyPosts())]
          : [grid(list.length, (i) => _PostTile(index: i, post: list[i]))],
    );
  }
}

// ───────────────────────── En-tête : bannière + avatar ─────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.wave,
    required this.profile,
    required this.onBack,
    required this.onShare,
    required this.onEditPhoto,
    required this.onEditProfile,
    required this.onMenu,
  });

  final Animation<double> wave;
  final UserProfile? profile;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onEditPhoto;
  final VoidCallback onEditProfile;
  final ValueChanged<_Menu> onMenu;

  static const _bannerHeight = 168.0;
  static const _avatar = 100.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final bh = _bannerHeight + top;

    return SizedBox(
      height: bh + 52,
      child: Stack(
        children: [
          // Bannière : image, ou grillage animé tant qu'elle manque / charge.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: bh,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PsMediaFrame(
                  gradient: PsBrand.fallbackMedia,
                  imageUrl: profile?.bannerUrl,
                ),
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: wave,
                    builder: (_, _) =>
                        CustomPaint(painter: _BannerWavePainter(wave.value)),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: top + 6,
            left: 12,
            child: _GlassIcon(
              icon: Icons.arrow_back_ios_new_rounded,
              label: l10n.actionGoBack,
              onTap: onBack,
            ),
          ),
          Positioned(
            top: top + 6,
            right: 12,
            child: Row(
              children: [
                _GlassIcon(
                  icon: Icons.ios_share_rounded,
                  label: l10n.profileShare,
                  onTap: onShare,
                ),
                const SizedBox(width: 8),
                PopupMenuButton<_Menu>(
                  tooltip: l10n.profileMore,
                  color: const Color(0xFF1B1636),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: PsBrand.fieldBorder),
                  ),
                  onSelected: onMenu,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _Menu.settings,
                      child: Text(
                        l10n.profileSettings,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    PopupMenuItem(
                      value: _Menu.signOut,
                      child: Text(
                        l10n.actionSignOut,
                        style: const TextStyle(color: PsBrand.error),
                      ),
                    ),
                  ],
                  child: const _GlassIconBody(icon: Icons.more_vert_rounded),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            top: bh - 52,
            child: ProfileAvatar(
              name: profile?.displayName ?? '',
              imageUrl: profile?.avatarUrl,
              size: _avatar,
              editLabel: l10n.profileChangePhoto,
              onEdit: onEditPhoto,
            ),
          ),
          Positioned(
            right: 20,
            top: bh + 8,
            child: _SmallGradientButton(
              label: l10n.profileEdit,
              onTap: onEditProfile,
            ),
          ),
        ],
      ),
    );
  }
}

/// Deux couches de vagues violettes + une dernière à la couleur de la page,
/// qui découpe la bannière en vague.
class _BannerWavePainter extends CustomPainter {
  const _BannerWavePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final phase = t * 2 * math.pi;

    void layer(Color c, double alpha, double base, double amp, double shift) {
      final path = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w; x += 6) {
        final y =
            h - base + math.sin(x / w * 3 * math.pi + phase + shift) * amp;
        path.lineTo(x, y);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = c.withValues(alpha: alpha));
    }

    layer(PsBrand.waveLight, 0.35, 48, 8, 1.2);
    layer(PsBrand.waveDeep, 0.75, 34, 10, 0);
    layer(PsBrand.welcomeBackgroundMid, 1, 18, 7, 2.4);
  }

  @override
  bool shouldRepaint(_BannerWavePainter old) => old.t != t;
}

class _GlassIconBody extends StatelessWidget {
  const _GlassIconBody({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: PsBrand.glassFill,
        border: Border.all(color: PsBrand.glassBorder),
      ),
      child: Icon(icon, size: 20, color: Colors.white),
    );
  }
}

class _GlassIcon extends StatelessWidget {
  const _GlassIcon({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: _GlassIconBody(icon: icon),
      ),
    );
  }
}

class _SmallGradientButton extends StatelessWidget {
  const _SmallGradientButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: const ShapeDecoration(
            gradient: PsBrand.vivid,
            shape: StadiumBorder(),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  widthFactor: 1,
                  child: ExcludeSemantics(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Identité, compteurs, puces ─────────────────────────

class _Bar extends StatelessWidget {
  const _Bar({required this.width, this.height = 16});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(8),
    ),
  );
}

/// Lien discret « Ajoutez … » qui ouvre le formulaire de modification.
class _AddHint extends StatelessWidget {
  const _AddHint({
    required this.label,
    required this.onTap,
    this.fontSize = 15,
  });
  final String label;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontStyle: FontStyle.italic,
            color: PsBrand.link,
          ),
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.profile, required this.onEdit});
  final UserProfile? profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = profile;
    if (p == null) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Bar(width: 170, height: 24),
          SizedBox(height: 10),
          _Bar(width: 120, height: 14),
          SizedBox(height: 10),
          _Bar(width: 260, height: 14),
        ],
      );
    }

    final sub = [
      if (p.handle != null) '@${p.handle}',
      if (p.country != null) p.country!,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (p.displayName.isEmpty)
          _AddHint(label: l10n.profileAddName, onTap: onEdit, fontSize: 22)
        else
          Row(
            children: [
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(
                    p.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: PsBrand.fieldFill,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: PsBrand.fieldBorder),
                ),
                child: Text(
                  l10n.profileRoleClient,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        if (sub.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            sub,
            style: const TextStyle(fontSize: 13.5, color: PsBrand.fieldHint),
          ),
        ],
        const SizedBox(height: 8),
        if (p.bio != null)
          Text(
            p.bio!,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: PsBrand.bodyText,
            ),
          )
        else
          _AddHint(label: l10n.profileAddBio, onTap: onEdit),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.profile, required this.locale});
  final UserProfile? profile;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = profile;
    Widget card(int? n, String label) => Expanded(
      child: Semantics(
        button: true,
        label: '${n == null ? '' : formatCount(n, locale: locale)} $label',
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _soon(context),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: PsBrand.fieldFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PsBrand.fieldBorder),
            ),
            child: ExcludeSemantics(
              child: Column(
                children: [
                  n == null
                      ? const _Bar(width: 40, height: 20)
                      : Text(
                          formatCount(n, locale: locale),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: PsBrand.fieldHint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Row(
      children: [
        card(p?.postCount, l10n.profilePosts),
        const SizedBox(width: 10),
        card(p?.followerCount, l10n.profileFollowers),
        const SizedBox(width: 10),
        card(p?.followingCount, l10n.profileFollowing),
      ],
    );
  }
}

class _RoleChips extends StatelessWidget {
  const _RoleChips({required this.profile});
  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roles = profile?.roles ?? const <ProfileRole>{};

    Widget chip(String label, {bool active = false}) => Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _soon(context),
          child: Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? PsBrand.violet.withValues(alpha: .18)
                  : PsBrand.fieldFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? PsBrand.fieldBorderFocus : PsBrand.fieldBorder,
              ),
            ),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (active) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Row(
      children: [
        chip(
          l10n.profileRoleClient,
          active: roles.contains(ProfileRole.client),
        ),
        const SizedBox(width: 10),
        chip(
          l10n.profileRoleCreator,
          active: roles.contains(ProfileRole.creator),
        ),
        const SizedBox(width: 10),
        chip(l10n.profileMyShops),
      ],
    );
  }
}

// ───────────────────────── Onglets, grille, à propos ─────────────────────────

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.selected,
    required this.onChanged,
    required this.labels,
  });

  final int selected;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Semantics(
              button: true,
              selected: selected == i,
              label: labels[i],
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onChanged(i),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: PsDurations.panel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: selected == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected == i
                                ? Colors.white
                                : PsBrand.fieldHint,
                          ),
                          child: Text(labels[i]),
                        ),
                        const SizedBox(height: 2),
                        AnimatedOpacity(
                          opacity: selected == i ? 1 : 0,
                          duration: PsDurations.panel,
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            size: 16,
                            color: PsBrand.amber,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Vignette à un seul coin coupé (haut droit), façon étiquette.
class _CutCornerClipper extends CustomClipper<Path> {
  const _CutCornerClipper({this.cut = 24, this.radius = 14});
  final double cut;
  final double radius;

  @override
  Path getClip(Size s) {
    final w = s.width;
    final h = s.height;
    final r = radius;
    return Path()
      ..moveTo(r, 0)
      ..lineTo(w - cut, 0)
      ..lineTo(w, cut)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  bool shouldReclip(_CutCornerClipper old) =>
      old.cut != cut || old.radius != radius;
}

class _PostTile extends StatelessWidget {
  const _PostTile({required this.index, this.post});
  final int index;
  final ProfilePost? post;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final gradients = PsBrand.mediaGradients;
    final p = post;

    return ClipPath(
      clipper: const _CutCornerClipper(),
      child: InkWell(
        onTap: () => _soon(context),
        // Sans image (ou pendant le chargement) : dégradé + grillage animé.
        child: PsMediaFrame(
          gradient: gradients[index % gradients.length],
          imageUrl: p?.thumbUrl,
          child: p == null
              ? null
              : Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.center,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: .55),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.play_arrow_outlined,
                            size: 15,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            formatCount(p.views, locale: locale),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _EmptyPosts extends StatelessWidget {
  const _EmptyPosts();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 36, 40, 0),
      child: Column(
        children: [
          const Icon(
            Icons.photo_library_outlined,
            size: 44,
            color: PsBrand.fieldHint,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.profileEmptyPosts,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: PsBrand.bodyText),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 200,
            child: PsGradientButton(
              label: l10n.profileEmptyPostsCta,
              onPressed: () => context.push(AppRoutes.create),
              expanded: true,
              gradient: PsBrand.vivid,
              pill: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About({
    required this.profile,
    required this.locale,
    required this.onEdit,
  });
  final UserProfile? profile;
  final String locale;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = profile;
    if (p == null) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: _Bar(width: 220, height: 16),
      );
    }

    Widget row(String label, String value) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PsBrand.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: PsBrand.fieldHint),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );

    final hasInfo = p.bio != null || p.country != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (p.bio != null) row(l10n.profileAboutBio, p.bio!),
          if (p.country != null) row(l10n.profileAboutCountry, p.country!),
          row(
            l10n.profileAboutMember,
            DateFormat.yMMMM(locale).format(p.memberSince),
          ),
          if (!hasInfo) ...[
            const SizedBox(height: 4),
            Text(
              l10n.profileAboutEmpty,
              style: const TextStyle(fontSize: 14.5, color: PsBrand.bodyText),
            ),
            _AddHint(label: l10n.profileAboutComplete, onTap: onEdit),
          ],
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry, this.compact = false});
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final body = Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.authErrorGeneric,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: PsBrand.bodyText),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 200,
            child: PsGradientButton(
              label: l10n.actionRetry,
              onPressed: onRetry,
              expanded: true,
              gradient: PsBrand.vivid,
              pill: true,
            ),
          ),
        ],
      ),
    );
    return compact ? body : Center(child: body);
  }
}
