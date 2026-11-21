import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Bannière (grillage animé tant qu'il n'y a pas d'image), retour, logo.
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

  static const _banner = 150.0;
  static const _logo = 92.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final bannerHeight = _banner + top;

    return SizedBox(
      height: bannerHeight + _logo / 2,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: bannerHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PsMediaFrame(
                  gradient: PsBrand.fallbackMedia,
                  imageUrl: shop.bannerUrl,
                  radius: 0,
                ),
                // Fondu vers le fond de la page : pas de ligne dure.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 56,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          PsBrand.welcomeBackgroundMid.withValues(alpha: 0),
                          PsBrand.welcomeBackgroundMid,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: top + 6,
            left: 8,
            child: PsBackButton(
              label: l10n.actionGoBack,
              onPressed: onBack,
              circled: true,
            ),
          ),
          if (onEdit != null)
            Positioned(
              top: top + 6,
              right: 8,
              child: Semantics(
                button: true,
                label: l10n.editShopTitle,
                excludeSemantics: true,
                child: Material(
                  color: Colors.black.withValues(alpha: .35),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onEdit,
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 20,
            top: bannerHeight - _logo / 2,
            child: _ShopLogo(shop: shop, size: _logo),
          ),
        ],
      ),
    );
  }
}

/// Logo carré aux coins arrondis, anneau en dégradé. Sans image : initiale.
class _ShopLogo extends StatelessWidget {
  const _ShopLogo({required this.shop, required this.size});
  final Shop shop;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = shop.name.trim();
    final initial = name.isEmpty ? '' : name.characters.first.toUpperCase();

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: PsBrand.vivid,
        boxShadow: [
          BoxShadow(
            color: PsBrand.violet.withValues(alpha: .45),
            blurRadius: 18,
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          color: PsBrand.welcomeBackgroundMid,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: PsMediaFrame(
            gradient: PsBrand.fallbackMedia,
            imageUrl: shop.logoUrl,
            radius: 0,
            semanticLabel: name.isEmpty ? null : name,
            child: shop.logoUrl != null
                ? null
                : Center(
                    child: Text(
                      initial,
                      style: TextStyle(
                        fontSize: size * .38,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
