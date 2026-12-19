import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

const _violet = Color(0xFF7C3AED);
const _blue = Color(0xFF3B82F6);

/// « Offre liée » : choisit l'une de MES offres disponibles (S5 / S6).
class PostLinkedOffer extends ConsumerWidget {
  const PostLinkedOffer({
    super.key,
    required this.offer,
    required this.onChanged,
  });

  final Offer? offer;
  final ValueChanged<Offer?> onChanged;

  Future<void> _pick(BuildContext context, List<Offer> offers) async {
    final available = [
      for (final o in offers)
        if (o.status == OfferStatus.available) o,
    ];
    if (available.isEmpty) {
      PsToast.info(context, AppLocalizations.of(context).createPostNoOffer);
      return;
    }
    final picked = await showPsSheet<Offer>(
      context,
      builder: (_) => _OfferSheet(offers: available, selectedId: offer?.id),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final locale = Localizations.localeOf(context).languageCode;
    final offers = ref.watch(myOffersProvider).value ?? const <Offer>[];
    final o = offer;

    return Semantics(
      button: true,
      label: o?.name ?? l10n.createPostLinkOffer,
      child: Material(
        color: PsGlass.fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(o == null ? 26 : 26),
          side: const BorderSide(color: PsGlass.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _pick(context, offers),
          child: SizedBox(
            height: o == null ? 64 : 84,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: o == null ? 16 : 10),
              child: Row(
                spacing: 12,
                children: [
                  if (o == null)
                    const Icon(
                      Icons.sell_outlined,
                      size: 24,
                      color: PsBrand.amber,
                    )
                  else
                    _Thumb(url: o.photoUrls.firstOrNull, size: 64, radius: 18),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          o?.name ?? l10n.createPostLinkOffer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PsText.bodyStrong.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        Text(
                          o == null
                              ? l10n.createPostLinkOfferHint
                              : l10n.createPostLinkedPrice,
                          style: PsText.caption.copyWith(
                            fontSize: 12,
                            color: p.textSecondary,
                          ),
                        ),
                        if (o != null)
                          Text(
                            o.priceLabel(locale),
                            style: PsText.caption.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: PsBrand.amber,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (o == null)
                    Icon(Icons.chevron_right_rounded, color: p.textSecondary)
                  else
                    IconButton(
                      tooltip: l10n.createPostUnlinkOffer,
                      onPressed: () => onChanged(null),
                      icon: Icon(Icons.close_rounded, color: p.textSecondary),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OfferSheet extends StatefulWidget {
  const _OfferSheet({required this.offers, required this.selectedId});
  final List<Offer> offers;
  final String? selectedId;

  @override
  State<_OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends State<_OfferSheet> {
  String? _id;

  @override
  void initState() {
    super.initState();
    _id = widget.selectedId;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final locale = Localizations.localeOf(context).languageCode;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 18),
          child: Text(
            l10n.createPostLinkOffer,
            textAlign: TextAlign.center,
            style: PsText.section.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
            ),
          ),
        ),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: widget.offers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final o = widget.offers[i];
              return Material(
                color: PsGlass.fill,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(color: PsGlass.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => setState(() => _id = o.id),
                  child: SizedBox(
                    height: 76,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        spacing: 12,
                        children: [
                          _Thumb(
                            url: o.photoUrls.firstOrNull,
                            size: 56,
                            radius: 18,
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(
                                  o.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PsText.bodyStrong.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  o.priceLabel(locale),
                                  style: PsText.caption.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: PsBrand.amber,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _Check(on: o.id == _id),
                          const SizedBox(width: 6),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Text(
            l10n.createPostLinkNote,
            style: PsText.caption.copyWith(
              fontSize: 12,
              color: p.textSecondary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Opacity(
            opacity: _id == null ? .4 : 1,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(26),
                onTap: _id == null
                    ? null
                    : () => Navigator.of(context)
                          .pop(widget.offers.firstWhere((o) => o.id == _id)),
                child: Ink(
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(colors: [_violet, _blue]),
                  ),
                  child: Center(
                    child: Text(
                      l10n.createPostLinkConfirm,
                      style: PsText.bodyStrong.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFF8FAFC),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: on ? const LinearGradient(colors: [_violet, _blue]) : null,
      border: on ? null : Border.all(color: const Color(0x40FFFFFF), width: 2),
    ),
    child: on
        ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
        : null,
  );
}

class _Thumb extends StatelessWidget {
  const _Thumb({this.url, required this.size, required this.radius});
  final String? url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: PsMediaFrame(
      gradient: PsBrand.fallbackMedia,
      imageUrl: url,
      radius: radius,
    ),
  );
}
