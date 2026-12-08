import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_bottom_bar.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_details.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_gallery.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_related.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_thumb_strip.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_top_bar.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_wide_layout.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/favorite_actions.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/presentation/open_conversation.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';

/// Maquette 09 : fiche d'une offre. Téléphone : photo puis carte de détails.
/// Tablette / ordinateur : photo à gauche, informations à droite.
class OfferScreen extends ConsumerStatefulWidget {
  const OfferScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends ConsumerState<OfferScreen> {
  String? _size;
  int _quantity = 1;

  final _gallery = PageController();
  int _photo = 0;

  @override
  void dispose() {
    _gallery.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.shops);
    }
  }

  void _soon() {
    PsToast.info(context, AppLocalizations.of(context).commonComingSoon);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offer = ref.watch(offerProvider(widget.id));

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: offer.when(
          loading: () => _plain(const CircularProgressIndicator()),
          error: (_, _) => _plain(_message(l10n.feedErrorTitle)),
          data: (o) =>
              o == null ? _plain(_message(l10n.offerNotFound)) : _detail(o),
        ),
      ),
    );
  }

  Widget _message(String text) =>
      Text(text, style: const TextStyle(fontSize: 16, color: Colors.white));

  /// Chargement, erreur ou offre introuvable : juste un retour et un message.
  Widget _plain(Widget child) {
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
            child: OfferTopBar(onBack: _close),
          ),
        ),
        Expanded(child: Center(child: child)),
      ],
    );
  }

  Widget _detail(Offer offer) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final wide = ScreenSize.of(context).hasTwoPanes;
    // Pas de « Message » sur un produit de ma propre boutique.
    final ownOffer =
        ref.watch(myShopsProvider).value?.any((s) => s.id == offer.shopId) ??
        false;
    final favorite = ref.watch(
      isFavoriteProvider(FavoriteRef.offer(widget.id).key),
    );
    // Les services n'ont pas de quantité. Le bouton affiche le total.
    final qty = offer.kind == OfferKind.service ? 1 : _quantity;
    final price = offer.priceLabel(locale, quantity: qty);
    final buyLabel = switch (offer.kind) {
      OfferKind.product => l10n.offerBuy(price),
      OfferKind.service => l10n.offerReserve(price),
      OfferKind.gastronomy => l10n.offerOrder(price),
    };

    final gallery = OfferGallery(
      photos: offer.photoUrls,
      controller: _gallery,
      onPage: (i) => setState(() => _photo = i),
    );
    final thumbs = OfferThumbStrip(
      photos: offer.photoUrls,
      selected: _photo,
      onSelect: (i) => _gallery.animateToPage(
        i,
        duration: PsDurations.screen,
        curve: Curves.easeOut,
      ),
    );
    final topBar = OfferTopBar(
      onBack: _close,
      favorite: favorite,
      onFavorite: () =>
          toggleFavorite(context, ref, FavoriteRef.offer(widget.id)),
    );
    final bottomBar = OfferBottomBar(
      buyLabel: buyLabel,
      onMessage: ownOffer
          ? null
          : () => openConversation(
              context,
              ref,
              kind: PeerKind.shop,
              id: offer.shopId,
              offerId: offer.id,
            ),
      onBuy: _soon,
    );
    OfferDetails details({
      double minHeight = 0,
      bool flat = false,
      Widget? header,
    }) => OfferDetails(
      offer: offer,
      minHeight: minHeight,
      flat: flat,
      size: _size ?? offer.sizes.firstOrNull,
      onSize: (s) => setState(() => _size = s),
      quantity: _quantity,
      onQuantity: (q) => setState(() => _quantity = q),
      header: header,
      footer: OfferRelated(offer: offer),
    );

    if (wide) {
      return OfferWideLayout(
        topBar: topBar,
        gallery: gallery,
        thumbs: thumbs,
        details: details(flat: true),
        bottomBar: bottomBar,
      );
    }

    final galleryHeight = (MediaQuery.sizeOf(context).height * .48).clamp(
      300.0,
      420.0,
    );
    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  // La carte remonte de 28 px sur la photo et va jusqu'en bas.
                  final minCard = (box.maxHeight - galleryHeight + 28)
                      .clamp(0.0, double.infinity)
                      .toDouble();
                  return SingleChildScrollView(
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: galleryHeight,
                          child: gallery,
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: galleryHeight - 28),
                          child: details(minHeight: minCard, header: thumbs),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            bottomBar,
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
              child: topBar,
            ),
          ),
        ),
      ],
    );
  }
}
