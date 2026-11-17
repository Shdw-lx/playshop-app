import 'dart:async';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

enum PsToastKind { success, info, warning, error }

/// Petites notifications passagères, au-dessus du contenu.
/// Usage : PsToast.success(context, 'Profil enregistré');
abstract final class PsToast {
  static OverlayEntry? _current;

  static void success(BuildContext c, String m) =>
      _show(c, m, PsToastKind.success);
  static void info(BuildContext c, String m) => _show(c, m, PsToastKind.info);
  static void warning(BuildContext c, String m) =>
      _show(c, m, PsToastKind.warning);
  static void error(BuildContext c, String m) => _show(c, m, PsToastKind.error);

  static void _show(BuildContext context, String message, PsToastKind kind) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _dismissNow();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastView(
        message: message,
        kind: kind,
        onDone: () => _remove(entry),
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  static void _remove(OverlayEntry entry) {
    if (!identical(_current, entry)) return;
    _current = null;
    entry.remove();
    entry.dispose();
  }

  static void _dismissNow() {
    final entry = _current;
    if (entry != null) _remove(entry);
  }
}

({Color color, IconData icon, Duration time}) _style(PsToastKind kind) =>
    switch (kind) {
      PsToastKind.success => (
        color: const Color(0xFF34D399),
        icon: Icons.check_circle_rounded,
        time: const Duration(seconds: 3),
      ),
      PsToastKind.info => (
        color: PsBrand.blue,
        icon: Icons.info_rounded,
        time: const Duration(milliseconds: 3500),
      ),
      PsToastKind.warning => (
        color: PsBrand.amber,
        icon: Icons.warning_amber_rounded,
        time: const Duration(seconds: 4),
      ),
      PsToastKind.error => (
        color: PsBrand.error,
        icon: Icons.error_rounded,
        time: const Duration(seconds: 5),
      ),
    };

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.message,
    required this.kind,
    required this.onDone,
  });
  final String message;
  final PsToastKind kind;
  final VoidCallback onDone;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: PsDurations.panel,
  );
  late final Animation<Offset> _slide = Tween(
    begin: const Offset(0, -0.6),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(_c);

  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _c.forward();
    _timer = Timer(_style(widget.kind).time, _dismiss);
  }

  Future<void> _dismiss() async {
    if (_closing || !mounted) return;
    _closing = true;
    _timer?.cancel();
    await _c.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _style(widget.kind);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final top = MediaQuery.paddingOf(context).top;

    Widget card = Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: _dismiss,
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) < 0) _dismiss();
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              s.color.withValues(alpha: .14),
              const Color(0xFF15113A),
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: s.color.withValues(alpha: .55)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .35),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: s.color.withValues(alpha: .2),
                ),
                child: Icon(s.icon, size: 22, color: s.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.message,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    card = FadeTransition(
      opacity: _c,
      child: reduce ? card : SlideTransition(position: _slide, child: card),
    );

    return Positioned(
      top: top + 12,
      left: 16,
      right: 16,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: card,
          ),
        ),
      ),
    );
  }
}
