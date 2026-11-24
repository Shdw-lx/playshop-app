import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// « Offre liée » : choisit l'une de MES offres disponibles.
class PostLinkedOffer extends ConsumerWidget {
  const PostLinkedOffer({
    super.key,
    required this.offer,
    required this.onChanged,
  });

  final Offer? offer;
  final ValueChanged<Offer?> onChanged;

  Future<void> _pick(BuildContext context, List<Offer> offers) async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final available = [
      for (final o in offers)
        if (o.status == OfferStatus.available) o,
    ];
    if (available.isEmpty) {
      PsToast.info(context, l10n.createPostNoOffer);
      return;
    }
    final picked = await showModalBottomSheet<Offer>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PsBrand.welcomeBackgroundTop,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          children: [
            for (final o in available)
              ListTile(
                leading: _Thumb(url: o.photoUrls.firstOrNull),
                title: Text(
                  o.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  o.priceLabel(locale),
                  style: const TextStyle(color: PsBrand.amber),
                ),
                trailing: o.id == offer?.id
                    ? const Icon(Icons.check_rounded, color: PsBrand.link)
                    : null,
                onTap: () => Navigator.of(ctx).pop(o),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final offers = ref.watch(myOffersProvider).value ?? const <Offer>[];
    final o = offer;

    return Semantics(
      button: true,
      label: o?.name ?? l10n.createPostLinkOffer,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _pick(context, offers),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: PsBrand.fieldFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: PsBrand.fieldBorder),
          ),
          child: Row(
            children: [
              _Thumb(url: o?.photoUrls.firstOrNull),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o?.name ?? l10n.createPostLinkOffer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    if (o != null)
                      Text(
                        o.priceLabel(locale),
                        style: const TextStyle(
                          fontSize: 13,
                          color: PsBrand.fieldHint,
                        ),
                      ),
                  ],
                ),
              ),
              if (o == null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: PsBrand.fieldHint,
                )
              else
                IconButton(
                  tooltip: l10n.createPostUnlinkOffer,
                  onPressed: () => onChanged(null),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: PsBrand.fieldHint,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({this.url});
  final String? url;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 46,
    height: 46,
    child: PsMediaFrame(
      gradient: PsBrand.fallbackMedia,
      imageUrl: url,
      radius: 12,
    ),
  );
}
