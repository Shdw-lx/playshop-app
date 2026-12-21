import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/shared/widgets/ps_round_button.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// En-tête du studio : retour à gauche, titre centré, fermer à droite (S1, S5).
class PostCreateHeader extends StatelessWidget {
  const PostCreateHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.onClose,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          PsRoundButton(
            icon: Icons.chevron_left_rounded,
            label: l10n.actionGoBack,
            onPressed: onBack,
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: PsColors.textPrimary,
                ),
              ),
            ),
          ),
          if (onClose != null)
            PsRoundButton(
              icon: Icons.close_rounded,
              label: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: onClose!,
            )
          else
            const SizedBox(width: 44),
        ],
      ),
    );
  }
}
