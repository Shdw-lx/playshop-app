import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Feuille de choix (vitesse, filtre) : renvoie la valeur touchée.
Future<T?> showStudioChoice<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  required T current,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          for (final (value, label) in options)
            ListTile(
              title: Text(label, style: const TextStyle(color: Colors.white)),
              trailing: value == current
                  ? const Icon(Icons.check_rounded, color: PsBrand.link)
                  : null,
              onTap: () => Navigator.of(ctx).pop(value),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Saisie d'un texte. Renvoie le texte, une chaîne vide pour le supprimer,
/// ou null si on annule.
Future<String?> showStudioText(BuildContext context, {String initial = ''}) {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: PsBrand.welcomeBackgroundTop,
      title: Text(l10n.studioText, style: const TextStyle(color: Colors.white)),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 60,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: l10n.studioTextHint,
          hintStyle: const TextStyle(color: PsBrand.fieldHint),
        ),
      ),
      actions: [
        if (initial.isNotEmpty)
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(''),
            child: Text(
              l10n.studioTextDelete,
              style: const TextStyle(color: PsBrand.error),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(l10n.studioCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
          child: Text(l10n.studioTextOk),
        ),
      ],
    ),
  );
}
