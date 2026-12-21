import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_round_button.dart';

/// En-tête de l'éditeur photo : fermer, titre, « Rétablir ».
class PhotoEditorHeader extends StatelessWidget {
  const PhotoEditorHeader({
    super.key,
    required this.canReset,
    required this.onReset,
  });

  final bool canReset;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          PsRoundButton(
            icon: Icons.close_rounded,
            label: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              l10n.photoTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: PsColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: canReset ? onReset : null,
            child: Text(l10n.photoReset),
          ),
        ],
      ),
    );
  }
}
