import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_kind.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_linked_offer.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_media_strip.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_video_card.dart';

/// Détails de la publication : média, légende, offre liée.
class PostDetailsForm extends StatelessWidget {
  const PostDetailsForm({
    super.key,
    required this.kind,
    required this.text,
    required this.images,
    required this.video,
    required this.offer,
    required this.onAddPhoto,
    required this.onRemovePhoto,
    required this.onPickVideo,
    required this.onRemoveVideo,
    required this.onOffer,
    required this.onSoon,
    required this.onEditVideo,
  });

  final PostKind kind;
  final TextEditingController text;
  final List<Uint8List> images;
  final PostVideo? video;
  final Offer? offer;
  final VoidCallback onAddPhoto;
  final ValueChanged<int> onRemovePhoto;
  final VoidCallback onPickVideo;
  final VoidCallback onRemoveVideo;
  final ValueChanged<Offer?> onOffer;
  final VoidCallback onSoon;
  final VoidCallback onEditVideo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const label = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: PsBrand.fieldHint,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (kind.hasPhotos) ...[
          PostMediaStrip(
            images: images,
            max: kind.maxPhotos,
            hint: kind == PostKind.carousel ? l10n.createPostMaxPhotos : null,
            onAdd: onAddPhoto,
            onRemove: onRemovePhoto,
          ),
          const SizedBox(height: 14),
        ],
        if (kind == PostKind.video) ...[
          PostVideoCard(
            video: video,
            onPick: onPickVideo,
            onRemove: onRemoveVideo,
            onEdit: onEditVideo,
          ),

          const SizedBox(height: 14),
        ],
        Container(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          decoration: BoxDecoration(
            color: PsBrand.fieldFill,
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: text,
            minLines: 4,
            maxLines: 8,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(
              fontSize: 16,
              height: 1.4,
              color: Colors.white,
            ),
            decoration: InputDecoration(
              hintText: l10n.createPostHint,
              hintStyle: const TextStyle(color: PsBrand.fieldHint),
              filled: false,
              fillColor: Colors.transparent,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              counterStyle: const TextStyle(color: PsBrand.fieldHint),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(l10n.createPostLinkedOffer, style: label),
        ),
        PostLinkedOffer(offer: offer, onChanged: onOffer),
        const SizedBox(height: 12),
        _SoonRow(
          onTap: onSoon,
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: PsBrand.fieldHint,
          ),
          child: Text(
            l10n.createPostVisibility,
            style: const TextStyle(fontSize: 15, color: Colors.white),
          ),
        ),
        const SizedBox(height: 8),
        _SoonRow(
          onTap: onSoon,
          trailing: Switch(value: false, onChanged: (_) => onSoon()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.createPostPartnership,
                style: const TextStyle(fontSize: 15, color: Colors.white),
              ),
              Text(
                l10n.createPostPartnershipSub,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: PsBrand.fieldHint,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SoonRow extends StatelessWidget {
  const _SoonRow({
    required this.child,
    required this.trailing,
    required this.onTap,
  });

  final Widget child;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(child: child),
          trailing,
        ],
      ),
    ),
  );
}
