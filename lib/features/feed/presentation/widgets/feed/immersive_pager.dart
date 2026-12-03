import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_page.dart';

/// Pages plein écran : on glisse vers le haut (ou molette, flèches du
/// clavier) pour passer à la publication suivante. Sert au fil, aux profils
/// et aux boutiques.
class ImmersivePager extends StatefulWidget {
  const ImmersivePager({
    super.key,
    required this.posts,
    required this.onLike,
    required this.onRemove,
    this.onNearEnd,
    this.onPageChanged,
    this.initialId,
  });

  final List<Post> posts;

  /// Publication affichée en premier (par défaut, la première).
  final String? initialId;
  final ValueChanged<String> onLike;
  final Future<bool> Function(String id) onRemove;

  /// Appelé à l'approche de la fin : charger la page suivante.
  final VoidCallback? onNearEnd;

  /// Appelé quand la publication affichée change.
  final ValueChanged<Post>? onPageChanged;

  @override
  State<ImmersivePager> createState() => _ImmersivePagerState();
}

class _ImmersivePagerState extends State<ImmersivePager> {
  late final PageController _page;
  bool _busy = false;
  DateTime _lastWheel = DateTime.fromMillisecondsSinceEpoch(0);
  int _current = 0;

  @override
  void initState() {
    super.initState();
    final start = widget.posts.indexWhere((p) => p.id == widget.initialId);
    _page = PageController(initialPage: start < 0 ? 0 : start);
    _current = _page.initialPage;
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _go(int delta) async {
    final count = widget.posts.length;
    if (_busy || !_page.hasClients || count == 0) return;
    final target = ((_page.page ?? 0).round() + delta).clamp(0, count - 1);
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
    final posts = widget.posts;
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
          itemCount: posts.length,
          onPageChanged: (i) {
            setState(() => _current = i);
            widget.onPageChanged?.call(posts[i]);
            if (i >= posts.length - 3) widget.onNearEnd?.call();
          },
          itemBuilder: (_, i) {
            final post = posts[i];
            return Listener(
              onPointerSignal: _onWheel,
              child: ImmersivePage(
                key: ValueKey('post-${post.id}'),
                post: post,
                active: i == _current,
                onLike: () => widget.onLike(post.id),
                onRemove: () => widget.onRemove(post.id),
              ),
            );
          },
        ),
      ),
    );
  }
}
