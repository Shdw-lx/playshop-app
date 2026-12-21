import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;
const _muted = PsColors.textSecondary;

/// Photos choisies (retirables). Vide : une grande tuile « Ajouter ».
class PostMediaStrip extends StatelessWidget {
  const PostMediaStrip({
    super.key,
    required this.images,
    required this.max,
    required this.onAdd,
    required this.onRemove,
    this.hint,
    this.onEdit,
  });

  final List<Uint8List> images;
  final int max;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final String? hint;
  final ValueChanged<int>? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (images.isEmpty) {
      return PostPickTile(
        icon: Icons.add_photo_alternate_outlined,
        title: l10n.createPostAddPhoto,
        hint: hint,
        onTap: onAdd,
      );
    }
    final canAdd = images.length < max;
    return SizedBox(
      height: 128,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length + (canAdd ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          if (i >= images.length) {
            return Semantics(
              button: true,
              label: l10n.createPostAddPhoto,
              child: Material(
                color: _glass,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(color: _line),
                ),
                child: InkWell(
                  onTap: onAdd,
                  child: const SizedBox(
                    width: 96,
                    child: Icon(Icons.add_rounded, color: _muted, size: 30),
                  ),
                ),
              ),
            );
          }
          return SizedBox(
            width: 96,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onTap: onEdit == null ? null : () => onEdit!(i),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.memory(
                      images[i],
                      fit: BoxFit.cover,
                      semanticLabel: l10n.postImageSemantic,
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: RemoveDot(
                    label: l10n.createPostRemovePhoto,
                    onTap: () => onRemove(i),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Petit bouton rond « retirer » posé sur un média.
class RemoveDot extends StatelessWidget {
  const RemoveDot({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        child: Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            color: Color(0x99000000),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close_rounded, size: 16, color: Colors.white),
        ),
      ),
    ),
  );
}

/// Grande tuile « Ajouter une photo / Choisir une vidéo ».
class PostPickTile extends StatelessWidget {
  const PostPickTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.hint,
  });

  final IconData icon;
  final String title;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: title,
    child: Material(
      color: _glass,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: _line),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 150,
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Container(
                width: 52,
                height: 52,
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [PsColors.accent, PsColors.accentBlue],
                  ),
                ),
                child: Icon(icon, size: 26, color: Colors.white),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: PsColors.textPrimary,
                ),
              ),
              if (hint != null)
                Text(
                  hint!,
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
