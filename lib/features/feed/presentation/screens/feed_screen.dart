import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_grid_view.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_header.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_split_view.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_tabs.dart';
import 'package:playshop_app/features/feed/presentation/widgets/upload/upload_banner.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';

/// Fil d'accueil. Téléphone : en-tête, onglets et grille de cartes.
/// Tablette / ordinateur : grille à gauche et visionneuse immersive à droite.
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

  Widget _grid(
    SessionStatus session, {
    ValueChanged<Post>? onOpen,
    bool tabs = true,
  }) {
    if (session == SessionStatus.unknown) return const SizedBox.shrink();
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: FeedHeader(),
        ),
        const UploadBanner(),
        Expanded(
          child: FeedGridView(
            controller: _scroll,
            showBanner: session != SessionStatus.signedIn,
            onOpen: onOpen,
            header: tabs ? const FeedTabs(maxWidth: 480) : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);

    if (ScreenSize.of(context).hasTwoPanes) {
      return Scaffold(
        backgroundColor: context.ps.background,
        body: FeedSplitView(
          gridBuilder: (onOpen) => _grid(session, onOpen: onOpen, tabs: false),
        ),
      );
    }
    return PsBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(bottom: false, child: _grid(session)),
      ),
    );
  }
}
