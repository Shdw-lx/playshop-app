import 'package:flutter/foundation.dart';

/// Chemins des images de l'identité glass (dossiers déclarés dans pubspec).
abstract final class PsAssets {
  static const _bg = 'assets/backgrounds/';
  static const _ill = 'assets/illustrations/';

  /// Fond de l'app : une image par plateforme (iOS / Android).
  static String get background => defaultTargetPlatform == TargetPlatform.iOS
      ? '${_bg}ps_bg_ios.webp'
      : '${_bg}ps_bg_android.webp';

  /// Transition : l'ancien appel `backdrop(...)` renvoie désormais le nouveau
  /// fond. À supprimer quand plus aucun écran ne l'appelle.
  @Deprecated('Utiliser PsAssets.background')
  static String backdrop({bool wide = false, int variant = 0}) => background;

  /// Panier 3D (0 à 3), pour le panneau de connexion et le splash.
  static String heroCart(int i) => '${_bg}ps_hero_cart_${'abcd'[i % 4]}.webp';
  // États vides.
  static const emptySearch = '${_ill}empty_search.webp';
  static const emptyFavorites = '${_ill}empty_favorites.webp';
  static const emptyMessages = '${_ill}empty_messages.webp';
  static const emptyCart = '${_ill}empty_cart.webp';

  // Objets flottants.
  static const floatingTag = '${_ill}floating_tag.webp';
  static const floatingGift = '${_ill}floating_gift.webp';
  static const floatingBag = '${_ill}floating_bag.webp';

  static const bagAlt = '${_ill}floating_bag_b.webp';
  static const basket = '${_ill}ps_basket.webp';
  static const chat = '${_ill}ps_chat.webp';
  static const cart = '${_ill}ps_cart.webp';

  // Icônes (SVG, dégradé intégré : non teintables).
  static String icon(String name) => 'assets/icons/filled/$name.svg';
  static String iconOutline(String name) =>
      'assets/icons/outline/${name}_outline.svg';

  // Marque.
  static const playshopP = 'assets/brand/playshop_p.svg';
  static const waveHand = 'assets/brand/wave_hand.svg';

  // Écrans de bienvenue (1 à 4).
  static String welcome(int i) => 'assets/onboarding/welcome_${i + 1}.webp';
}
