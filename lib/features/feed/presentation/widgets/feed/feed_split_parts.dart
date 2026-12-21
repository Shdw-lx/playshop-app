import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_panel.dart';
import 'package:playshop_app/shared/widgets/ps_round_button.dart';

/// Colonne des commentaires, à droite du média (grand écran).
class FeedCommentsColumn extends StatelessWidget {
  const FeedCommentsColumn({
    super.key,
    required this.postId,
    required this.onClose,
  });

  final String postId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.ps.background,
        border: const Border(left: BorderSide(color: PsGlass.border)),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              // Suit la publication affichée : se recharge quand elle change.
              child: CommentsPanel(key: ValueKey(postId), postId: postId),
            ),
            Positioned(
              top: 4,
              right: 8,
              child: PsRoundButton(
                icon: Icons.close_rounded,
                label: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pastille « Cartes » : referme les commentaires et rouvre la grille.
class FeedCardsButton extends StatelessWidget {
  const FeedCardsButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: PsColors.surfaceGlassStrong,
        shape: const StadiumBorder(side: BorderSide(color: PsColors.white14)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                const Icon(
                  Icons.grid_view_rounded,
                  size: 18,
                  color: Colors.white,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
