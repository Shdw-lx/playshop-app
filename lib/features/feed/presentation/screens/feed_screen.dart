import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/feed/data/feed_layout_provider.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_composer.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_empty.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_floating_bar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_immersive_view.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_posts.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_visitor_banner.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Fil d'actualité : visiteur (07) ou connecté (08), en liste ou en plein
/// écran selon le réglage. La barre du haut flotte au-dessus du contenu.
class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _scroll = ScrollController();

  /// Hauteur de la barre (sans la zone du haut de l'écran).
  static const _barHeight = 60.0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final signedIn = session == SessionStatus.signedIn;
    // Immersif pour tout le monde (visiteurs compris), sauf réglage contraire.
    final immersive = ref.watch(feedLayoutProvider) == FeedLayout.immersive;

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Stack(
              children: [
                if (session == SessionStatus.unknown)
                  const SizedBox.shrink() // on attend la session : rien à montrer
                else if (immersive)
                  const Positioned.fill(child: FeedImmersiveView())
                else
                  _list(signedIn),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ListenableBuilder(
                    listenable: _scroll,
                    builder: (context, _) {
                      final offset = _scroll.hasClients && !immersive
                          ? _scroll.offset
                          : 0.0;
                      return FeedFloatingBar(
                        progress: offset / 60,
                        showName: !immersive,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _list(bool signedIn) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top;

    return SafeArea(
      top: false,
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, top + _barHeight + 8, 16, 24),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: signedIn ? const FeedComposer() : const _VisitorTop(),
                ),
                if (signedIn)
                  const FeedPostsSliver()
                else
                  SliverToBoxAdapter(
                    child: FeedEmpty(
                      title: l10n.feedEmptyTitle,
                      body: l10n.feedPopularEmpty,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitorTop extends StatelessWidget {
  const _VisitorTop();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FeedVisitorBanner(),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text(
            l10n.feedPopularTitle,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
