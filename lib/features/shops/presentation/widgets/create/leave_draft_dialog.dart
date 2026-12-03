import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

enum LeaveDraftChoice { keep, discard, stay }

/// Fenêtre affichée quand on quitte la création avec un brouillon en cours.
/// Une fermeture par l'extérieur vaut « continuer la création ».
Future<LeaveDraftChoice?> showLeaveDraftDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);

  return showDialog<LeaveDraftChoice>(
    context: context,
    builder: (ctx) {
      void pick(LeaveDraftChoice c) => Navigator.of(ctx).pop(c);

      return Dialog(
        backgroundColor: const Color(0xFF171233),
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: PsBrand.fieldBorder),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                const Icon(
                  Icons.edit_note_rounded,
                  size: 40,
                  color: PsBrand.fieldBorderFocus,
                ),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.createShopLeaveTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  l10n.createShopLeaveBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.4,
                    color: PsBrand.bodyText,
                  ),
                ),
                const SizedBox(height: 4),
                PsGradientButton(
                  label: l10n.createShopLeaveKeep,
                  onPressed: () => pick(LeaveDraftChoice.keep),
                  expanded: true,
                  gradient: PsBrand.vivid,
                  pill: true,
                ),
                TextButton(
                  onPressed: () => pick(LeaveDraftChoice.stay),
                  child: Text(
                    l10n.createShopLeaveStay,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => pick(LeaveDraftChoice.discard),
                  child: Text(
                    l10n.createShopLeaveDiscard,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: PsBrand.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
