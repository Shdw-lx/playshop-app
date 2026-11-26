import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Retour à gauche, cœur à droite (si [onFavorite] est donné).
class OfferTopBar extends StatelessWidget {
  const OfferTopBar({
    super.key,
    required this.onBack,
    this.onFavorite,
    this.favorite = false,
  });

  final VoidCallback onBack;
  final VoidCallback? onFavorite;
  final bool favorite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        PsBackButton(
          label: MaterialLocalizations.of(context).backButtonTooltip,
          circled: true,
          onPressed: onBack,
        ),
        const Spacer(),
        if (onFavorite != null)
          Semantics(
            button: true,
            label: l10n.offerFavorite,
            selected: favorite,
            excludeSemantics: true,
            child: InkResponse(
              onTap: onFavorite,
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: .35),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Center(
                    child: PsIcon(
                      PsIconName.love,
                      size: 20,
                      outlined: !favorite,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
