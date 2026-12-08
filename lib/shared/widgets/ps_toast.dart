import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_glass_card.dart';

enum PsToastKind { success, error, info }

/// Petit message en pilule (ajouté au panier, coupon invalide, connexion
/// perdue…). `bottomOffset` : à régler au-dessus de la barre de navigation.
void showPsToast(
  BuildContext context,
  String message, {
  PsToastKind kind = PsToastKind.info,
  String? actionLabel,
  VoidCallback? onAction,
  double bottomOffset = 96,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottomOffset),
        duration: Duration(seconds: actionLabel == null ? 3 : 5),
        content: _ToastBody(
          message: message,
          kind: kind,
          actionLabel: actionLabel,
          onAction: () {
            messenger.hideCurrentSnackBar();
            onAction?.call();
          },
        ),
      ),
    );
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
      PsToastKind.success => (Icons.check_circle_rounded, p.success),
      PsToastKind.error => (Icons.error_rounded, p.danger),
      PsToastKind.info => (Icons.info_rounded, p.accentBlue),
    };

    return PsGlassCard(
      blur: true,
      radius: PsGlass.radiusButton,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: PsSpacing.md),
          Expanded(
            child: Text(
              message,
              style: PsText.secondary.copyWith(color: p.textPrimary),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: PsText.bodyStrong.copyWith(color: p.accentViolet),
              ),
            ),
        ],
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

  static void info(BuildContext context, String message) =>
      showPsToast(context, message, kind: PsToastKind.info);
}
