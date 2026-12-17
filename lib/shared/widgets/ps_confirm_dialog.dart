import 'package:flutter/material.dart';
import 'package:playshop_app/shared/widgets/ps_dialog.dart';

/// Demande confirmation avant une action irréversible. Renvoie vrai si
/// l'utilisateur confirme.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String? message,
}) async {
  final ok = await showPsDialog(
    context,
    kind: PsDialogKind.danger,
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    cancelLabel: MaterialLocalizations.of(context).cancelButtonLabel,
  );
  return ok ?? false;
}
