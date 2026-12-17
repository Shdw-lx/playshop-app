import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_button.dart';
import 'package:playshop_app/shared/widgets/ps_glass_card.dart';
import 'package:playshop_app/shared/widgets/ps_shadow_frame.dart';

enum PsDialogKind { confirm, danger, success, warning, info }

/// Ouvre une modale centrée (pas un bottom sheet). Renvoie true si l'action
/// principale est choisie, false pour « annuler », null si fermée.
/// Sans `cancelLabel`, un seul bouton est affiché (succès, information).
Future<bool?> showPsDialog(
  BuildContext context, {
  required PsDialogKind kind,
  required String title,
  String? message,
  required String confirmLabel,
  String? cancelLabel,
  IconData? icon,
  bool showClose = false,
  bool barrierDismissible = true,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: const Color(0xB3000000),
    builder: (_) => _PsDialog(
      kind: kind,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      icon: icon,
      showClose: showClose,
    ),
  );
}

class _PsDialog extends StatelessWidget {
  const _PsDialog({
    required this.kind,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.icon,
    required this.showClose,
  });

  final PsDialogKind kind;
  final String title;
  final String? message;
  final String confirmLabel;
  final String? cancelLabel;
  final IconData? icon;
  final bool showClose;

  Color _color(PsPalette p) => switch (kind) {
    PsDialogKind.confirm => p.accent,
    PsDialogKind.danger => p.danger,
    PsDialogKind.success => p.success,
    PsDialogKind.warning => p.warning,
    PsDialogKind.info => p.accentBlue,
  };

  IconData get _icon =>
      icon ??
      switch (kind) {
        PsDialogKind.confirm => Icons.help_outline_rounded,
        PsDialogKind.danger => Icons.error_outline_rounded,
        PsDialogKind.success => Icons.check_rounded,
        PsDialogKind.warning => Icons.warning_amber_rounded,
        PsDialogKind.info => Icons.info_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final color = _color(p);
    final confirm = PsButton(
      label: confirmLabel,
      kind: kind == PsDialogKind.danger
          ? PsButtonKind.danger
          : PsButtonKind.primary,
      onPressed: () => Navigator.of(context).pop(true),
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: PsSpacing.xl,
        vertical: PsSpacing.xl,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: _NeonFrame(
          color: color,
          child: PsGlassCard(
            blur: true,
            radius: PsGlass.radiusDialog,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showClose)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.close_rounded, color: p.textSecondary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.18),
                    border: Border.all(color: color.withValues(alpha: 0.6)),
                  ),
                  child: Icon(_icon, color: color, size: 28),
                ),
                const SizedBox(height: PsSpacing.lg),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: PsText.section.copyWith(color: p.textPrimary),
                ),
                if (message != null) ...[
                  const SizedBox(height: PsSpacing.sm),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: PsText.secondary.copyWith(color: p.textSecondary),
                  ),
                ],
                const SizedBox(height: PsSpacing.xl),
                if (cancelLabel == null)
                  confirm
                else
                  Row(
                    children: [
                      Expanded(
                        child: PsButton(
                          label: cancelLabel!,
                          kind: PsButtonKind.secondary,
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                      ),
                      const SizedBox(width: PsSpacing.md),
                      Expanded(child: confirm),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Contour fin teinté + halo doux de la couleur du ton. Pas de flou
/// supplémentaire : seulement une ombre colorée, légère pour les petits appareils.
class _NeonFrame extends StatelessWidget {
  const _NeonFrame({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(PsGlass.radiusDialog);
    return PsShadowFrame(
      radius: PsGlass.radiusDialog,
      shadows: [
        BoxShadow(
          color: color.withValues(alpha: 0.28),
          blurRadius: 32,
          spreadRadius: -2,
        ),
      ],
      child: Container(
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: child,
      ),
    );
  }
}
