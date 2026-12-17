import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_card.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';
import 'package:playshop_app/shared/widgets/ps_round_button.dart';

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
    final p = context.ps;
    final inFeed = ref
        .watch(feedControllerProvider)
        .value
        ?.where((x) => x.id == id)
        .firstOrNull;
    // Lien partagé : si la publication n'est pas dans le fil, on la demande.
    final AsyncValue<Post?> post = inFeed != null
        ? AsyncData(inFeed)
        : ref.watch(postProvider(id));

    Widget message(String text) => Center(
      child: Text(text, style: PsText.body.copyWith(color: p.textPrimary)),
    );

    return PsBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PsRoundButton(
                        icon: Icons.chevron_left_rounded,
                        label: l10n.actionGoBack,
                        onPressed: () => _close(context),
                      ),
                    ),
                  ),
                  Expanded(
                    child: post.when(
                      loading: () => Center(
                        child: CircularProgressIndicator(color: p.accent),
                      ),
                      error: (_, _) => message(l10n.feedErrorTitle),
                      data: (x) {
                        if (x == null) return message(l10n.postNotFound);
                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          children: [PostCard(post: x)],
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
