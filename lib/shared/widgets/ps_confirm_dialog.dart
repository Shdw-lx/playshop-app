import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Demande confirmation avant une action irréversible. Renvoie vrai si
/// l'utilisateur confirme.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String confirmLabel,
}) async {
  final cancel = MaterialLocalizations.of(context).cancelButtonLabel;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: PsBrand.welcomeBackgroundTop,
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(cancel, style: const TextStyle(color: Colors.white)),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            confirmLabel,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: PsBrand.error,
            ),
          ),
        ),
      ],
    ),
  );
  return ok ?? false;
}
