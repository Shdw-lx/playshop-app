import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Photos choisies (retirables). Vide : une grande tuile « Ajouter ».
class PostMediaStrip extends StatelessWidget {
  const PostMediaStrip({
    super.key,
    required this.images,
    required this.max,
    required this.onAdd,
    required this.onRemove,
    this.hint,
  });

  final List<Uint8List> images;
  final int max;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final String? hint;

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
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length + (canAdd ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          if (i >= images.length) {
            return Semantics(
              button: true,
              label: l10n.createPostAddPhoto,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onAdd,
                child: Container(
                  width: 100,
                  decoration: BoxDecoration(
                    color: PsBrand.fieldFill,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white70,
                    size: 32,
                  ),
                ),
              ),
            );
          }
          return SizedBox(
            width: 112,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.memory(
                    images[i],
                    fit: BoxFit.cover,
                    semanticLabel: l10n.postImageSemantic,
                  ),
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: Semantics(
                    button: true,
                    label: l10n.createPostRemovePhoto,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => onRemove(i),
                      child: Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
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
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: PsBrand.fieldFill,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Colors.white70),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            if (hint != null)
              Text(
                hint!,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: PsBrand.fieldHint,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
