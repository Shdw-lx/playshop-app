import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_actions.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_details.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_gallery.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_phone_layout.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_shop_pill.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_thumb_strip.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_top_bar.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_wide_layout.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/favorite_actions.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/presentation/open_conversation.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/shared/widgets/blurred_cover.dart';

/// Une fiche d'offre en mode immersif (maquette 2.1). Chaque page garde sa
/// taille choisie et sa photo courante.
class OfferPage extends ConsumerStatefulWidget {
  const OfferPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<OfferPage> createState() => _OfferPageState();
}

class _OfferPageState extends ConsumerState<OfferPage> {
  String? _size;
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

  void _soon() =>
      PsToast.info(context, AppLocalizations.of(context).commonComingSoon);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offer = ref.watch(offerProvider(widget.id));

    return offer.when(
      loading: () => _plain(const CircularProgressIndicator()),
      error: (_, _) => _plain(_message(l10n.feedErrorTitle)),
      data: (o) =>
          o == null ? _plain(_message(l10n.offerNotFound)) : _detail(o),
    );
  }

  Widget _message(String text) =>
      Text(text, style: PsText.body.copyWith(color: context.ps.textPrimary));

  /// Chargement, erreur ou offre introuvable : juste un retour et un message.
  Widget _plain(Widget child) {
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
    final verb = switch (offer.kind) {
      OfferKind.product => l10n.offerBuyVerb,
      OfferKind.service => l10n.offerReserveVerb,
      OfferKind.gastronomy => l10n.offerOrderVerb,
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
      shop: OfferShopPill(offer: offer),
    );
    final details = OfferDetails(
      offer: offer,
      size: _size ?? offer.sizes.firstOrNull,
      onSize: (s) => setState(() => _size = s),
      actions: OfferActions(
        verb: verb,
        price: offer.priceLabel(locale),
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
      ),
    );

    final content = wide
        ? OfferWideLayout(
            topBar: topBar,
            gallery: gallery,
            thumbs: thumbs,
            details: details,
          )
        : OfferPhoneLayout(
            topBar: topBar,
            gallery: gallery,
            thumbs: thumbs,
            details: details,
          );

    // Fond : la photo affichée, en flou (elle change quand on glisse).
    final photos = offer.photoUrls;
    final url = photos.isEmpty
        ? null
        : photos[_photo.clamp(0, photos.length - 1)];
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: BlurredCover(
              key: ValueKey(url),
              url: url,
              decodeWidth: 64,
              dim: .5,
            ),
          ),
        ),
        content,
      ],
    );
  }
}
