/// Chemins des images de l'identité néon (dossiers déclarés dans pubspec).
abstract final class PsAssets {
  static const _bg = 'assets/backgrounds/';
  static const _ill = 'assets/illustrations/';

  static const _wide = ['ps_bg_waves_a', 'ps_bg_waves_b'];
  static const _portrait = [
    'ps_bg_waves_a_portrait',
    'ps_bg_waves_b_portrait',
    'ps_bg_portrait_c',
    'ps_bg_portrait_d',
    'ps_bg_portrait_e',
  ];

  /// Fond de vagues : paysage sur grand écran, portrait sur téléphone.
  static String backdrop({required bool wide, int variant = 0}) {
    final list = wide ? _wide : _portrait;
    return '$_bg${list[variant % list.length]}.webp';
  }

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
