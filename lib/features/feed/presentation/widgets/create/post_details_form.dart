import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_form_parts.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_kind.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_linked_offer.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_media_strip.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_text_composer.dart';
import 'package:playshop_app/features/sounds/domain/sound.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _muted = PsColors.textSecondary;
const _chevron = Icon(Icons.chevron_right_rounded, color: _muted);

/// Détails de la publication (S5, P4) : média ou texte, offre liée, réglages.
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
    required this.sound,
    required this.onSound,
    required this.onEditPhoto,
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
  final Sound? sound;
  final VoidCallback onSound;
  final ValueChanged<int> onEditPhoto;

  bool get _isText => kind == PostKind.text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      children: [
        if (_isText)
          PostTextComposer(controller: text, onSoon: onSoon)
        else
          _media(l10n),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            l10n.createPostLinkedOffer,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _muted,
            ),
          ),
        ),
        PostLinkedOffer(offer: offer, onChanged: onOffer),
        const SizedBox(height: 12),
        // Le serveur refuse un son sur un texte seul (sans média ni offre).
        if (!_isText || offer != null) ...[
          PostSoonRow(
            onTap: onSound,
            title: l10n.createPostSound,
            subtitle: sound?.label ?? l10n.createPostSoundHint,
            trailing: _chevron,
          ),
          const SizedBox(height: 10),
        ],
        if (!_isText) ...[
          PostSoonRow(
            onTap: onSoon,
            title: l10n.createPostVisibility,
            trailing: _chevron,
          ),
          const SizedBox(height: 10),
          PostSoonRow(
            onTap: onSoon,
            title: l10n.createPostPartnership,
            subtitle: l10n.createPostPartnershipSub,
            trailing: Switch(value: false, onChanged: (_) => onSoon()),
          ),
        ],
      ],
    );
  }

  Widget _media(AppLocalizations l10n) {
    final v = video;
    final lead =
        (kind == PostKind.video && v != null) ||
        (kind == PostKind.photo && images.isNotEmpty);
    if (lead) {
      final isVideo = kind == PostKind.video;
      return SizedBox(
        height: 128,
        child: Row(
          spacing: 12,
          children: [
            PostLeadTile(
              image: isVideo ? null : images.first,
              video: v,
              removeLabel: isVideo
                  ? l10n.createPostVideoRemove
                  : l10n.createPostRemovePhoto,
              onTap: isVideo ? onEditVideo : () => onEditPhoto(0),
              onRemove: isVideo ? onRemoveVideo : () => onRemovePhoto(0),
            ),
            Expanded(child: PostCaption(controller: text, tall: true)),
          ],
        ),
      );
    }
    return Column(
      children: [
        if (kind.hasPhotos)
          PostMediaStrip(
            images: images,
            max: kind.maxPhotos,
            hint: kind == PostKind.carousel ? l10n.createPostMaxPhotos : null,
            onAdd: onAddPhoto,
            onRemove: onRemovePhoto,
            onEdit: onEditPhoto,
          ),
        if (kind == PostKind.video)
          PostPickTile(
            icon: Icons.videocam_outlined,
            title: l10n.createPostVideoPick,
            hint: l10n.createPostVideoMax,
            onTap: onPickVideo,
          ),
        const SizedBox(height: 14),
        PostCaption(controller: text, tall: false),
      ],
    );
  }
}
