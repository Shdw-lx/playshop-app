import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_media_strip.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;
const _muted = PsColors.textSecondary;
const _white = PsColors.textPrimary;

/// Vignette du média principal (photo ou vidéo) avec sa croix de retrait.
class PostLeadTile extends StatelessWidget {
  const PostLeadTile({
    super.key,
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
    final time = _duration;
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
                          colors: [PsColors.warm, PsColors.amberDeep],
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
                          if (time != null)
                            Positioned(
                              left: 10,
                              bottom: 8,
                              child: Text(
                                time,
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

/// Zone de légende en verre (photo, vidéo, carrousel).
class PostCaption extends StatelessWidget {
  const PostCaption({super.key, required this.controller, required this.tall});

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

/// Ligne de réglage en verre : titre, sous-titre et élément de fin.
class PostSoonRow extends StatelessWidget {
  const PostSoonRow({
    super.key,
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
