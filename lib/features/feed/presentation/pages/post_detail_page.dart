import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_card.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Une publication seule (ouverte par un lien partagé ou depuis les favoris).
class PostDetailPage extends ConsumerWidget {
  const PostDetailPage({super.key, required this.id});

  final String id;

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.feed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final inFeed = ref
        .watch(feedControllerProvider)
        .value
        ?.where((p) => p.id == id)
        .firstOrNull;
    // Lien partagé : si la publication n'est pas dans le fil, on la demande.
    final AsyncValue<Post?> post = inFeed != null
        ? AsyncData(inFeed)
        : ref.watch(postProvider(id));

    Widget message(String text) => Center(
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, color: Colors.white),
      ),
    );

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PsBackButton(
                        label: l10n.actionGoBack,
                        circled: true,
                        onPressed: () => _close(context),
                      ),
                    ),
                  ),
                  Expanded(
                    child: post.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => message(l10n.feedErrorTitle),
                      data: (p) {
                        if (p == null) return message(l10n.postNotFound);
                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          children: [PostCard(post: p)],
                        );
                      },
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
