import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_assets.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_backdrop_image.dart';
import 'package:playshop_app/shared/widgets/ps_brand_header.dart';
import 'package:playshop_app/shared/widgets/ps_wordmark.dart';

/// Colonne gauche des écrans connexion / inscription (maquettes 05 et 06) :
/// fond de vagues sombre, logo, accroche, trois pastilles (centrés dans
/// l'espace libre) et panier 3D en bas. Elle passe derrière le formulaire,
/// dont le coin arrondi en cache [rightInset] pixels.
class AuthHeroPanel extends StatelessWidget {
  const AuthHeroPanel({super.key, this.rightInset = 0});

  final double rightInset;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: PsBrand.welcomeBackground),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth - rightInset;
          final h = c.maxHeight;
          final big = w >= 480;
          final showImage = h >= 520;
          // Le panier occupe ~64 % de la largeur de l'image : on l'agrandit
          // pour qu'il remplisse la colonne, sans dépasser 46 % de la hauteur.
          final imageW = math.min(w * 1.45, h * .46 * 16 / 9);
          final imageH = showImage ? imageW * 9 / 16 : 0.0;
          final pad = big ? 40.0 : 24.0;

          return Stack(
            children: [
              const Positioned.fill(
                child: PsBackdropImage(variant: 2, dim: .5),
              ),
              const Positioned.fill(child: _Glow()),
              if (showImage)
                Positioned(
                  left: w / 2 - imageW / 2,
                  bottom: 0,
                  width: imageW,
                  child: _HeroImage(width: imageW),
                ),
              Positioned(
                left: 0,
                top: 0,
                right: rightInset,
                bottom: imageH,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(pad, 28, pad, 12),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _Texts(big: big, pills: h - imageH >= 470),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Logo, accroche et pastilles : un seul bloc, réduit s'il manque de place.
class _Texts extends StatelessWidget {
  const _Texts({required this.big, required this.pills});

  final bool big;
  final bool pills;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PsBrandHeader(logoHeight: big ? 72 : 56),
        const SizedBox(height: 8),
        PsWordmark(size: big ? 40 : 32, business: true),
        const SizedBox(height: 24),
        Text(
          '${l10n.authHeroLead} ${l10n.authHeroAccent}\n${l10n.authHeroTail}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: big ? 32 : 24,
            fontWeight: FontWeight.w800,
            height: 1.2,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${l10n.authHeroBody} '),
                TextSpan(
                  text: l10n.authHeroBodyAccent,
                  style: const TextStyle(color: PsBrand.link),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: big ? 15 : 14,
              height: 1.45,
              color: PsBrand.bodyText,
            ),
          ),
        ),
        if (pills) ...[
          const SizedBox(height: 24),
          SizedBox(
            width: 190,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Pill(Icons.shopping_bag_outlined, l10n.authHeroBuy),
                _Pill(Icons.share_outlined, l10n.authHeroShare),
                _Pill(Icons.people_outline_rounded, l10n.authHeroConnect),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Halo violet derrière le panier.
class _Glow extends StatelessWidget {
  const _Glow();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, 1),
            radius: 1,
            colors: [Color(0x663A1FA8), Color(0x00000000)],
          ),
        ),
      ),
    );
  }
}

/// Panier 3D à ses proportions d'origine, fondu sur le haut et les côtés pour
/// se mêler au fond de la colonne.
class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.white],
        stops: [0, 0.16],
      ).createShader(r),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0, 0.16, 0.84, 1],
        ).createShader(r),
        child: Image.asset(
          PsAssets.heroCart(0),
          width: width,
          fit: BoxFit.fitWidth,
          cacheWidth: 1400,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => SizedBox(width: width),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      constraints: const BoxConstraints(minWidth: 150),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: .09)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: PsBrand.link),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
