import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_shadow_frame.dart';

enum PsToastKind { success, error, warning, info }

OverlayEntry? _current;

/// Pilule de verre en haut de l'écran (maquette M13) : ajouté aux favoris,
/// coupon invalide, connexion perdue… Un seul toast à la fois ; glisser vers
/// le haut le ferme. `bottomOffset` est conservé pour compatibilité (ignoré).
void showPsToast(
  BuildContext context,
  String message, {
  PsToastKind kind = PsToastKind.info,
  String? actionLabel,
  VoidCallback? onAction,
  double bottomOffset = 0,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _current?.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _ToastHost(
      message: message,
      kind: kind,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: Duration(seconds: actionLabel == null ? 3 : 5),
      onClosed: () {
        entry.remove();
        if (_current == entry) _current = null;
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

class _ToastHost extends StatefulWidget {
  const _ToastHost({
    required this.message,
    required this.kind,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
    required this.onClosed,
  });

  final String message;
  final PsToastKind kind;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final VoidCallback onClosed;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost>
    with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    reverseDuration: const Duration(milliseconds: 180),
  );
  late final _curve = CurvedAnimation(
    parent: _anim,
    curve: Curves.easeOutCubic,
  );
  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _anim.forward();
    _timer = Timer(widget.duration, _close);
  }

  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    _timer?.cancel();
    await _anim.reverse();
    widget.onClosed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 8;
    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, -1.4),
          end: Offset.zero,
        ).animate(_curve),
        child: FadeTransition(
          opacity: _curve,
          child: Material(
            type: MaterialType.transparency,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: GestureDetector(
                  onVerticalDragEnd: (d) {
                    if ((d.primaryVelocity ?? 0) < -150) _close();
                  },
                  child: Semantics(
                    liveRegion: true,
                    child: _ToastBody(
                      message: widget.message,
                      kind: widget.kind,
                      actionLabel: widget.actionLabel,
                      onAction: () {
                        _close();
                        widget.onAction?.call();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastBody extends StatelessWidget {
  const _ToastBody({
    required this.message,
    required this.kind,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final PsToastKind kind;
  final String? actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final (IconData icon, Color color) = switch (kind) {
      PsToastKind.success => (Icons.check_rounded, p.success),
      PsToastKind.error => (Icons.notifications_none_rounded, p.danger),
      PsToastKind.warning => (Icons.notifications_none_rounded, p.warning),
      PsToastKind.info => (Icons.info_outline_rounded, p.accentBlue),
    };
    final radius = BorderRadius.circular(32);

    return PsShadowFrame(
      radius: 32,
      shadows: const [
        BoxShadow(
          color: Color(0x8C000000),
          blurRadius: 60,
          offset: Offset(0, 24),
        ),
      ],
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xD620212C),
              borderRadius: radius,
              border: Border.all(color: color.withValues(alpha: 0.18)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, 12, 18, 12),
              child: Row(
                spacing: 12,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.2),
                      border: Border.all(color: color.withValues(alpha: 0.5)),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  Expanded(
                    child: Text(
                      message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: PsText.bodyStrong.copyWith(
                        fontSize: 14,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  if (actionLabel != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onAction,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          actionLabel!,
                          style: PsText.bodyStrong.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: p.accentViolet,
                          ),
                        ),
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

/// Ancienne façon d'appeler les toasts : PsToast.success(context, 'Texte').
abstract final class PsToast {
  static void success(BuildContext context, String message) =>
      showPsToast(context, message, kind: PsToastKind.success);

  static void error(BuildContext context, String message) =>
      showPsToast(context, message, kind: PsToastKind.error);

  static void warning(BuildContext context, String message) =>
      showPsToast(context, message, kind: PsToastKind.warning);

  static void info(BuildContext context, String message) =>
      showPsToast(context, message, kind: PsToastKind.info);
}
