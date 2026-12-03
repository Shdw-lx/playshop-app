import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_floating_bar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_grid_view.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_split_view.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Fil d'accueil. Téléphone : grille de cartes. Tablette / ordinateur : grille
/// à gauche et visionneuse immersive à droite. La barre du haut flotte.
class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _grid(SessionStatus session, {ValueChanged<Post>? onOpen}) {
    return Stack(
      children: [
        if (session != SessionStatus.unknown)
          Positioned.fill(
            child: FeedGridView(
              controller: _scroll,
              showBanner: session != SessionStatus.signedIn,
              onOpen: onOpen,
            ),
          ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ListenableBuilder(
            listenable: _scroll,
            builder: (context, _) {
              final offset = _scroll.hasClients ? _scroll.offset : 0.0;
              return FeedFloatingBar(progress: offset / 60, showName: true);
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final wide = ScreenSize.of(context).hasTwoPanes;

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: wide
          ? FeedSplitView(
              gridBuilder: (onOpen) => _grid(session, onOpen: onOpen),
            )
          : PsGlowBackground(child: _grid(session)),
    );
  }
}
