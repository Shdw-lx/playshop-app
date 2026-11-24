import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Feuille « Annoncer dans le fil » : un mot facultatif, puis on publie.
Future<void> showAnnounceOfferSheet(BuildContext context, Offer offer) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AnnounceSheet(offer: offer),
  );
}

class _AnnounceSheet extends ConsumerStatefulWidget {
  const _AnnounceSheet({required this.offer});
  final Offer offer;

  @override
  ConsumerState<_AnnounceSheet> createState() => _AnnounceSheetState();
}

class _AnnounceSheetState extends ConsumerState<_AnnounceSheet> {
  final _text = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final messenger = Navigator.of(context);
    final offer = widget.offer;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(feedRepositoryProvider)
          .create(
            PostDraft(
              text: _text.text,
              shopId: offer.shopId,
              productId: offer.id,
            ),
          );
      ref
        ..invalidate(feedControllerProvider)
        ..invalidate(shopPostsProvider(offer.shopId));
      if (!mounted) return;
      messenger.pop();
      PsToast.success(context, l10n.offerAnnounced);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.authErrorGeneric;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.offerAnnounce,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.offer.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: PsBrand.bodyText),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _text,
              enabled: !_busy,
              maxLines: 4,
              minLines: 2,
              maxLength: 500,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: l10n.offerAnnounceHint,
                hintStyle: const TextStyle(color: PsBrand.fieldHint),
                filled: true,
                fillColor: PsBrand.fieldFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: PsBrand.fieldBorder),
                ),
              ),
            ),
            Text(
              l10n.offerAnnounceNote,
              style: const TextStyle(fontSize: 12.5, color: PsBrand.fieldHint),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: PsBrand.error)),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _publish,
                child: _busy
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.offerAnnouncePublish),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
