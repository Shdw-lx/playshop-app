import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_dock.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_panel.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_tabs.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_pager.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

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
                child: PsGlowBackground(child: widget.gridBuilder(_select)),
              ),
            ),
          ),
        ),
        if (!open) const VerticalDivider(width: 1, color: PsBrand.fieldBorder),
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
                          child: _CardsButton(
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
                              ? _CommentsColumn(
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

class _CommentsColumn extends StatelessWidget {
  const _CommentsColumn({required this.postId, required this.onClose});

  final String postId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: PsBrand.welcomeBackgroundTop,
        border: Border(left: BorderSide(color: PsBrand.fieldBorder)),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              // Suit la publication affichée : se recharge quand elle change.
              child: CommentsPanel(key: ValueKey(postId), postId: postId),
            ),
            Positioned(
              top: 4,
              right: 6,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardsButton extends StatelessWidget {
  const _CardsButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.black.withValues(alpha: .45),
        shape: StadiumBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: .2)),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                const Icon(
                  Icons.grid_view_rounded,
                  size: 18,
                  color: Colors.white,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
