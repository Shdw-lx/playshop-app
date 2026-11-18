import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/data/feed_items_provider.dart';
import 'package:playshop_app/features/feed/domain/feed_item.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_empty.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_page.dart';

/// Fil en plein écran : on glisse vers le haut (ou molette, flèches du
/// clavier) pour passer au contenu suivant.
class FeedImmersiveView extends ConsumerStatefulWidget {
  const FeedImmersiveView({super.key});

  @override
  ConsumerState<FeedImmersiveView> createState() => _FeedImmersiveViewState();
}

class _FeedImmersiveViewState extends ConsumerState<FeedImmersiveView> {
  final _page = PageController();
  int _count = 0;
  bool _busy = false;
  DateTime _lastWheel = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _go(int delta) async {
    if (_busy || !_page.hasClients || _count == 0) return;
    final target = ((_page.page ?? 0).round() + delta).clamp(0, _count - 1);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 380);
    _busy = true;
    await _page.animateToPage(
      target,
      duration: duration,
      curve: Curves.easeOutCubic,
    );
    _busy = false;
  }

  /// Un geste de molette ou de pavé tactile = une page. Les évènements de
  /// l'inertie qui suivent sont ignorés tant que le flot n'est pas terminé.
  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (e) {
      final dy = (e as PointerScrollEvent).scrollDelta.dy;
      final now = DateTime.now();
      final quiet =
          now.difference(_lastWheel) > const Duration(milliseconds: 180);
      _lastWheel = now;
      if (quiet && !_busy && dy.abs() > 4) _go(dy > 0 ? 1 : -1);
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.pageDown) {
      _go(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.pageUp) {
      _go(-1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top + 80;

    Widget message(String title, String body) => Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, top, 16, 0),
        child: FeedEmpty(title: title, body: body),
      ),
    );

    return ref
        .watch(feedItemsProvider)
        .when(
          // Après un j'aime, on garde la vue affichée au lieu de la refaire.
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => message(l10n.feedErrorTitle, l10n.feedErrorBody),
          data: (items) {
            _count = items.length;
            if (items.isEmpty) {
              return message(l10n.feedEmptyTitle, l10n.feedEmptyBody);
            }
            return Focus(
              autofocus: true,
              onKeyEvent: _onKey,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                  },
                ),
                child: PageView.builder(
                  controller: _page,
                  scrollDirection: Axis.vertical,
                  allowImplicitScrolling: true,
                  itemCount: items.length,
                  itemBuilder: (_, i) => Listener(
                    onPointerSignal: _onWheel,
                    child: ImmersivePage(
                      key: ValueKey(switch (items[i]) {
                        PostItem(:final post) => 'post-${post.id}',
                        OfferItem(:final offer) => 'offer-${offer.id}',
                      }),
                      item: items[i],
                    ),
                  ),
                ),
              ),
            );
          },
        );
  }
}
