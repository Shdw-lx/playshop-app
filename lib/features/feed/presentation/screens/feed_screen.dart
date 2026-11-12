import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_composer.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_empty.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_header.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_posts.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_visitor_banner.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Fil d'actualité : visiteur (07) ou connecté (08).
class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  const FeedHeader(),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          sliver: SliverMainAxisGroup(
                            slivers: [
                              SliverToBoxAdapter(
                                child: signedIn
                                    ? const FeedComposer()
                                    : const _VisitorTop(),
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
                  ),
                ],
              ),
            ),
          ),
        ),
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
