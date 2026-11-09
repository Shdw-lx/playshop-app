import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/shared/utils/count_format.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Slivers for the signed-in user's post grid and its loading/empty/error states.
class ProfilePostsSlivers extends ConsumerWidget {
  const ProfilePostsSlivers({
    super.key,
    required this.onPostTap,
    required this.onRetry,
  });
  final VoidCallback onPostTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(myPostsProvider);
    Widget grid(int count, Widget Function(int) itemBuilder) => SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (_, index) => itemBuilder(index),
          childCount: count,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.75,
        ),
      ),
    );

    return posts.when(
      loading: () =>
          grid(6, (index) => _PostTile(index: index, onTap: onPostTap)),
      error: (_, _) => SliverToBoxAdapter(
        child: ProfileErrorView(compact: true, onRetry: onRetry),
      ),
      data: (list) => list.isEmpty
          ? const SliverToBoxAdapter(child: _EmptyPosts())
          : grid(
              list.length,
              (index) =>
                  _PostTile(index: index, post: list[index], onTap: onPostTap),
            ),
    );
  }
}

/// Vignette à un seul coin coupé (haut droit), façon étiquette.
class _CutCornerClipper extends CustomClipper<Path> {
  const _CutCornerClipper();

  /// Taille de la coupe (haut droit) et arrondi des autres coins.
  static const double _cut = 24;
  static const double _radius = 14;

  @override
  Path getClip(Size s) {
    final w = s.width;
    final h = s.height;
    return Path()
      ..moveTo(_radius, 0)
      ..lineTo(w - _cut, 0)
      ..lineTo(w, _cut)
      ..lineTo(w, h - _radius)
      ..quadraticBezierTo(w, h, w - _radius, h)
      ..lineTo(_radius, h)
      ..quadraticBezierTo(0, h, 0, h - _radius)
      ..lineTo(0, _radius)
      ..quadraticBezierTo(0, 0, _radius, 0)
      ..close();
  }

  @override
  bool shouldReclip(_CutCornerClipper old) => false;
}

class _PostTile extends StatelessWidget {
  const _PostTile({required this.index, required this.onTap, this.post});
  final int index;
  final ProfilePost? post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final gradients = PsBrand.mediaGradients;
    final item = post;

    return ClipPath(
      clipper: const _CutCornerClipper(),
      child: InkWell(
        onTap: onTap,
        child: PsMediaFrame(
          gradient: gradients[index % gradients.length],
          imageUrl: item?.thumbUrl,
          radius: 0,
          child: item == null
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
                            formatCount(item.views, locale: locale),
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

class ProfileErrorView extends StatelessWidget {
  const ProfileErrorView({
    super.key,
    required this.onRetry,
    this.compact = false,
  });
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
