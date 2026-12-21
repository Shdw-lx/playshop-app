import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_dock.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_split_parts.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_tabs.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_pager.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';

/// Le fil sur grand écran : cartes à gauche, visionneuse immersive à droite.
/// Icône commentaire : les cartes se replient, les commentaires s'ouvrent à
/// droite du média ; un nouveau clic referme tout.
class FeedSplitView extends ConsumerStatefulWidget {
  const FeedSplitView({super.key, required this.gridBuilder});

  /// Construit la grille ; `onOpen` doit être appelé quand on touche une carte.
  final Widget Function(ValueChanged<Post> onOpen) gridBuilder;

  @override
  ConsumerState<FeedSplitView> createState() => _FeedSplitViewState();
}

class _FeedSplitViewState extends ConsumerState<FeedSplitView> {
  static const _commentsWidth = 380.0;

  /// Publication choisie dans la grille (recrée la visionneuse sur elle).
  String? _selectedId;

  /// Publication actuellement affichée (suit le défilement).
  String? _currentId;

  bool _commentsOpen = false;

  void _select(Post p) => setState(() {
    _selectedId = p.id;
    _currentId = p.id;
  });

  void _toggleComments() => setState(() => _commentsOpen = !_commentsOpen);

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.of(context);
    final open = size.isExpanded && _commentsOpen;
    final paneWidth = size.isExpanded ? 380.0 : 330.0;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);

    return Row(
      children: [
        // Cartes : repliées (pas détruites) quand les commentaires sont ouverts.
        AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          width: open ? 0 : paneWidth,
          child: ClipRect(
            child: ExcludeFocus(
              excluding: open,
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: paneWidth,
                maxWidth: paneWidth,
                child: PsBackground(
                  child: SafeArea(
                    bottom: false,
                    child: widget.gridBuilder(_select),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!open) const VerticalDivider(width: 1, color: PsGlass.border),
        Expanded(child: _detail(size, open, duration)),
      ],
    );
  }

  Widget _detail(ScreenSize size, bool open, Duration duration) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(feedControllerProvider.notifier);

    Widget message(String text) => Center(
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, color: Colors.white),
      ),
    );

    return ColoredBox(
      color: Colors.black,
      child: ref
          .watch(feedControllerProvider)
          .when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => message(l10n.feedErrorTitle),
            data: (posts) {
              if (posts.isEmpty) return message(l10n.feedEmptyTitle);
              final currentId = _currentId ?? posts.first.id;

              final media = Stack(
                fit: StackFit.expand,
                children: [
                  ClipRect(
                    child: ImmersivePager(
                      key: ValueKey(_selectedId),
                      posts: posts,
                      initialId: _selectedId,
                      onLike: controller.toggleLike,
                      onRemove: controller.remove,
                      onNearEnd: controller.loadMore,
                      onPageChanged: (p) => setState(() => _currentId = p.id),
                    ),
                  ),
                  const SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: SizedBox(height: 44, child: FeedTabs()),
                      ),
                    ),
                  ),
                  if (open)
                    SafeArea(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 20, 0, 0),
                          child: FeedCardsButton(
                            label: l10n.feedShowCards,
                            onTap: _toggleComments,
                          ),
                        ),
                      ),
                    ),
                ],
              );
              if (!size.isExpanded) return media;

              return CommentsDock(
                onToggle: _toggleComments,
                child: Row(
                  children: [
                    Expanded(child: media),
                    AnimatedContainer(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      width: open ? _commentsWidth : 0,
                      child: ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.centerLeft,
                          minWidth: _commentsWidth,
                          maxWidth: _commentsWidth,
                          child: open
                              ? FeedCommentsColumn(
                                  postId: currentId,
                                  onClose: _toggleComments,
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }
}
