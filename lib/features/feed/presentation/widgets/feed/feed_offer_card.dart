import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/shared/utils/format_price.dart';
import 'package:playshop_app/shared/widgets/ps_cut_corner_clipper.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Une offre dans le fil : grande photo, cadre en forme d'étiquette.
class FeedOfferCard extends StatelessWidget {
  const FeedOfferCard({super.key, required this.offer});
  final Offer offer;

  static const _shape = PsCutCornerClipper(cut: 34, radius: 22);

  String _note(AppLocalizations l10n) => switch (offer.kind) {
    OfferKind.product => l10n.feedOfferNoteProduct,
    OfferKind.service => l10n.feedOfferNoteService,
    OfferKind.gastronomy => l10n.feedOfferNoteGastronomy,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final price = formatFcfa(offer.priceFcfa, locale: locale);
    final gradients = PsBrand.mediaGradients;
    final city = offer.shopCity;
    final shopLine = city == null || city.isEmpty
        ? offer.shopName
        : '${offer.shopName} · $city';
    final count = offer.photos.length;
    final cta = offer.kind == OfferKind.service
        ? l10n.feedOfferReserve
        : l10n.feedOfferView;

    return Semantics(
      button: true,
      label: '${offer.name}, $price',
      excludeSemantics: true,
      child: CustomPaint(
        foregroundPainter: const _TagBorderPainter(_shape),
        child: ClipPath(
          clipper: _shape,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: const BoxDecoration(gradient: PsBrand.cardFill),
              child: InkWell(
                onTap: () => context.push(AppRoutes.offerPath(offer.id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: 4 / 3,
                          child: PsMediaFrame(
                            gradient:
                                gradients[offer.id.hashCode.abs() %
                                    gradients.length],
                            imageBytes: count == 0 ? null : offer.photos.first,
                            radius: 0,
                          ),
                        ),
                        if (count > 1)
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: _Count(count),
                          ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shopLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: PsBrand.bodyText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            offer.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19,
                              height: 1.25,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                price,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: PsBrand.amber,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _note(l10n),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: PsBrand.bodyText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _ViewButton(label: cta),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastille avec le nombre de photos quand l'article en a plusieurs.
class _Count extends StatelessWidget {
  const _Count(this.count);
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          const Icon(
            Icons.photo_library_outlined,
            size: 14,
            color: Colors.white,
          ),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewButton extends StatelessWidget {
  const _ViewButton({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: PsBrand.violet.withValues(alpha: .22),
        border: Border.all(color: PsBrand.violet.withValues(alpha: .6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: PsBrand.link,
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: PsBrand.link,
          ),
        ],
      ),
    );
  }
}

/// Bordure fine qui suit la forme étiquette (y compris le coin coupé).
class _TagBorderPainter extends CustomPainter {
  const _TagBorderPainter(this.shape);
  final PsCutCornerClipper shape;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      shape.getClip(size),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = PsBrand.violet.withValues(alpha: .45),
    );
  }

  @override
  bool shouldRepaint(_TagBorderPainter old) => false;
}
