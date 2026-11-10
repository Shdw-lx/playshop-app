import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Icônes signature PlayShop (SVG multicolores, dégradés intégrés :
/// ne PAS les teinter avec un colorFilter).
enum PsIconName {
  home('home'),
  discover('discover'),
  search('search'),
  createPost('create-post'),
  chat('chat'),
  notifications('notifications'),
  profile('profile'),
  settings('settings'),
  store('store'),
  marketBag('market-bag'),
  tag('tag'),
  wallet('wallet'),
  verified('verified'),
  analytics('analytics'),
  love('love'),
  community('community'),
  delivery('delivery'),
  playshopMark('playshop-mark'),

  // Ajoutées pour les boutiques, le fil et Découvrir.
  arrowLeft('arrow-left'),
  chevronRight('chevron-right'),
  share('share'),
  more('more'),
  bookmark('bookmark'),
  star('star'),
  filter('filter'),
  photo('photo'),
  video('video'),
  package('package'),
  briefcase('briefcase'),
  gem('gem'),
  pin('pin'),
  check('check'),
  shirt('shirt'),
  phone('phone'),
  beauty('beauty'),
  crown('crown'),
  pen('pen'),
  gift('gift');

  const PsIconName(this.file);
  final String file;
}

class PsIcon extends StatelessWidget {
  const PsIcon(
    this.name, {
    super.key,
    this.outlined = false,
    this.size = PsSizes.icon,
    this.semanticLabel,
    this.color,
  });

  final PsIconName name;

  /// Variante contour (état inactif) ou pleine (état actif/sélectionné).
  final bool outlined;
  final double size;

  /// Obligatoire si l'icône porte seule le sens (bouton sans texte).
  /// Null = icône décorative, exclue de l'arbre sémantique.
  final String? semanticLabel;

  /// Teinte unie (barre de navigation). Null = dégradés d'origine.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final path = outlined
        ? 'assets/icons/outline/${name.file}_outline.svg'
        : 'assets/icons/filled/${name.file}.svg';
    return SvgPicture.asset(
      path,
      width: size,
      height: size,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color!, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
