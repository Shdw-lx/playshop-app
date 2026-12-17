import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/shared/widgets/ps_round_button.dart';

/// Bannière (halo violet, ou image), retour, modifier (propriétaire), logo.
class ShopHeader extends StatelessWidget {
  const ShopHeader({
    super.key,
    required this.shop,
    required this.onBack,
    this.onEdit,
  });

  final Shop shop;
  final VoidCallback onBack;

  /// Seulement pour le propriétaire.
  final VoidCallback? onEdit;

  static const _logo = 88.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final banner = top + 166;
    final logoTop = banner - 60;

    return SizedBox(
      height: logoTop + _logo,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: banner,
            child: _Banner(url: shop.bannerUrl),
          ),
          Positioned(
            top: top + 8,
            left: 16,
            child: PsRoundButton(
              icon: Icons.chevron_left_rounded,
              label: l10n.actionGoBack,
              onPressed: onBack,
            ),
          ),
          if (onEdit != null)
            Positioned(
              top: top + 8,
              right: 16,
              child: PsRoundButton(
                icon: Icons.edit_outlined,
                label: l10n.editShopTitle,
                onPressed: onEdit!,
              ),
            ),
          Positioned(
            left: 20,
            top: logoTop,
            child: _ShopLogo(shop: shop),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.url});
  final String? url;

  @override
  Widget build(BuildContext context) {
    final bg = context.ps.background;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (url != null)
          PsMediaFrame(
            gradient: PsBrand.fallbackMedia,
            imageUrl: url,
            radius: 0,
          ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x667C3AED), Color(0x007C3AED)],
            ),
          ),
        ),
        // Avec une image : fondu vers le fond, pas de ligne dure.
        if (url != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 64,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [bg.withValues(alpha: 0), bg],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Logo carré arrondi, anneau sombre. Sans image : initiale sur dégradé.
class _ShopLogo extends StatelessWidget {
  const _ShopLogo({required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final name = shop.name.trim();
    final initial = name.isEmpty ? '' : name.characters.first.toUpperCase();

    return Container(
      width: ShopHeader._logo,
      height: ShopHeader._logo,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.ps.background,
        borderRadius: BorderRadius.circular(26),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: PsMediaFrame(
          gradient: PsBrand.vivid,
          imageUrl: shop.logoUrl,
          radius: 0,
          semanticLabel: name.isEmpty ? null : name,
          child: shop.logoUrl != null
              ? null
              : Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
