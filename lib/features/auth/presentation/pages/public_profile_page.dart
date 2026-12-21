import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_posts.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_stats.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/public_profile_header.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/public_profile_identity.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/presentation/open_conversation.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/utils/navigation.dart';

/// Maquette 12 : le profil d'un autre utilisateur, ouvert par son @pseudo.
class PublicProfilePage extends ConsumerStatefulWidget {
  const PublicProfilePage({super.key, required this.username, this.userId});

  final String username;
  final String? userId;

  @override
  ConsumerState<PublicProfilePage> createState() => _PublicProfilePageState();
}

class _PublicProfilePageState extends ConsumerState<PublicProfilePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(publicProfileProvider(widget.username));

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: profile.when(
        data: (p) => p == null
            ? _NotFound(
                message: l10n.profileNotFound,
                onBack: () => closeOrGo(context, AppRoutes.feed),
              )
            : _content(p),
        loading: () => _content(null),
        error: (_, _) => ProfileErrorView(
          onRetry: () => ref.invalidate(publicProfileProvider(widget.username)),
        ),
      ),
    );
  }

  Widget _content(UserProfile? p) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final uid = widget.userId ?? p?.id;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: PublicProfileHeader(
            wave: _wave,
            profile: p,
            onBack: () => closeOrGo(context, AppRoutes.feed),
            onShare: () => showComingSoon(context),
            onFollow: () => showComingSoon(context),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PublicProfileIdentity(profile: p),
                if (uid != null) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton(
                      onPressed: () => openConversation(
                        context,
                        ref,
                        kind: PeerKind.user,
                        id: uid,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: PsBrand.fieldBorder),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        l10n.shopActionMessage,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                ProfileStats(
                  profile: p,
                  locale: locale,
                  onTap: () => showComingSoon(context),
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.profilePosts,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ProfilePostsSlivers(
          userId: widget.userId ?? p?.id,
          mine: false,
          onPostTap: (post) {
            if (uid != null) {
              context.push(AppRoutes.userPostsPath(uid, start: post.id));
            }
          },
          onRetry: () {},
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.message, required this.onBack});

  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
              TextButton(
                onPressed: onBack,
                child: Text(AppLocalizations.of(context).actionGoBack),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
