import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_kind.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_linked_offer.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_media_strip.dart';
import 'package:playshop_app/features/sounds/domain/sound.dart';

const _glass = Color(0x8C1A1A22);
const _line = Color(0x1AFFFFFF);
const _muted = Color(0xFF9CA3AF);
const _white = Color(0xFFF8FAFC);

/// Détails de la publication (S5) : média + légende, offre liée, réglages.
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = video;
    final lead =
        (kind == PostKind.video && v != null) ||
        (kind == PostKind.photo && images.isNotEmpty);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      children: [
        if (lead)
          SizedBox(
            height: 128,
            child: Row(
              spacing: 12,
              children: [
                _LeadTile(
                  image: kind == PostKind.photo ? images.first : null,
                  video: v,
                  removeLabel: kind == PostKind.video
                      ? l10n.createPostVideoRemove
                      : l10n.createPostRemovePhoto,
                  onTap: kind == PostKind.video ? onEditVideo : null,
                  onRemove: kind == PostKind.video
                      ? onRemoveVideo
                      : () => onRemovePhoto(0),
                ),
                Expanded(child: _Caption(controller: text, tall: true)),
              ],
            ),
          )
        else ...[
          if (kind.hasPhotos)
            PostMediaStrip(
              images: images,
              max: kind.maxPhotos,
              hint: kind == PostKind.carousel ? l10n.createPostMaxPhotos : null,
              onAdd: onAddPhoto,
              onRemove: onRemovePhoto,
            ),
          if (kind == PostKind.video)
            PostPickTile(
              icon: Icons.videocam_outlined,
              title: l10n.createPostVideoPick,
              hint: l10n.createPostVideoMax,
              onTap: onPickVideo,
            ),
          if (kind != PostKind.text) const SizedBox(height: 14),
          _Caption(controller: text, tall: false),
        ],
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
        if (kind != PostKind.text || offer != null) ...[
          _SoonRow(
            onTap: onSound,
            title: l10n.createPostSound,
            subtitle: sound?.label ?? l10n.createPostSoundHint,
            trailing: const Icon(Icons.chevron_right_rounded, color: _muted),
          ),
          const SizedBox(height: 10),
        ],
        _SoonRow(
          onTap: onSoon,
          title: l10n.createPostVisibility,
          trailing: const Icon(Icons.chevron_right_rounded, color: _muted),
        ),
        const SizedBox(height: 10),
        _SoonRow(
          onTap: onSoon,
          title: l10n.createPostPartnership,
          subtitle: l10n.createPostPartnershipSub,
          trailing: Switch(value: false, onChanged: (_) => onSoon()),
        ),
      ],
    );
  }
}

class _LeadTile extends StatelessWidget {
  const _LeadTile({
    required this.image,
    required this.video,
    required this.removeLabel,
    required this.onRemove,
    this.onTap,
  });

  final Uint8List? image;
  final PostVideo? video;
  final String removeLabel;
  final VoidCallback onRemove;
  final VoidCallback? onTap;

  String? get _duration {
    final d = video?.edit?.output ?? video?.duration;
    if (d == null) return null;
    return '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final img = image;
    return SizedBox(
      width: 96,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: onTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: img != null
                  ? Image.memory(img, fit: BoxFit.cover)
                  : DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFF5B544), Color(0xFFB45309)],
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                          if (_duration != null)
                            Positioned(
                              left: 10,
                              bottom: 8,
                              child: Text(
                                _duration!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: RemoveDot(label: removeLabel, onTap: onRemove),
          ),
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.controller, required this.tall});

  final TextEditingController controller;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      decoration: BoxDecoration(
        color: _glass,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _line),
      ),
      child: TextField(
        controller: controller,
        expands: tall,
        minLines: tall ? null : 4,
        maxLines: tall ? null : 8,
        maxLength: 1000,
        textAlignVertical: TextAlignVertical.top,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(fontSize: 14, height: 1.4, color: _white),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).createPostHint,
          hintStyle: const TextStyle(color: _muted),
          filled: false,
          fillColor: Colors.transparent,
          isDense: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          counterStyle: const TextStyle(fontSize: 11, color: _muted),
        ),
      ),
    );
  }
}

class _SoonRow extends StatelessWidget {
  const _SoonRow({
    required this.title,
    required this.trailing,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: _glass,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: const BorderSide(color: _line),
    ),
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _white,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    ),
  );
}
