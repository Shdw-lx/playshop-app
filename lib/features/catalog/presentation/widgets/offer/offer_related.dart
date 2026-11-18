import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/shared/utils/format_price.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// « Autres articles de la boutique » : mêmes boutique, prix différents.
class OfferRelated extends ConsumerWidget {
  const OfferRelated({super.key, required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(relatedOffersProvider(offer.id)).value;
    if (items == null || items.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.offerRelatedTitle(offer.shopName),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              const gap = 12.0;
              final w = (box.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [for (final o in items) _Tile(offer: o, width: w)],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.offer, required this.width});

  final Offer offer;
  final double width;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return SizedBox(
      width: width,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(AppRoutes.offerPath(offer.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: offer.photos.isEmpty
                    ? PsMediaFrame(gradient: PsBrand.fallbackMedia, radius: 0)
                    : Image.memory(offer.photos.first, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              offer.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              formatFcfa(offer.priceFcfa, locale: locale),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: PsBrand.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
