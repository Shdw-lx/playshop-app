import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Posé sur la photo : retour à gauche, cœur à droite (si [onFavorite] est
/// donné), et [shop] (pastille de la boutique) sous le retour.
class OfferTopBar extends StatelessWidget {
  const OfferTopBar({
    super.key,
    required this.onBack,
    this.onFavorite,
    this.favorite = false,
    this.shop,
  });

  final VoidCallback onBack;
  final VoidCallback? onFavorite;
  final bool favorite;
  final Widget? shop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _RoundButton(
              label: MaterialLocalizations.of(context).backButtonTooltip,
              onTap: onBack,
              child: Icon(
                Icons.chevron_left_rounded,
                size: 28,
                color: p.textPrimary,
              ),
            ),
            const Spacer(),
            if (onFavorite != null)
              _RoundButton(
                label: l10n.offerFavorite,
                selected: favorite,
                onTap: onFavorite!,
                child: Icon(
                  favorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 22,
                  color: favorite ? p.danger : p.textPrimary,
                ),
              ),
          ],
        ),
        if (shop != null) ...[const SizedBox(height: 12), shop!],
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.label,
    required this.onTap,
    required this.child,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      selected: selected,
      excludeSemantics: true,
      child: Material(
        color: const Color(0x8C1A1A22),
        shape: const CircleBorder(side: BorderSide(color: Color(0x1AFFFFFF))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Center(child: child)),
        ),
      ),
    );
  }
}
