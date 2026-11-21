import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Avatar rond : anneau en dégradé, liseré à la couleur de la page, petit
/// crayon. Sans photo : initiale (ou silhouette) sur le fond animé.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    required this.size,
    this.editLabel,
    this.onEdit,
    this.imageUrl,
    this.imageBytes,
  });

  final String name;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final double size;
  final String? editLabel;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? ''
        : trimmed.characters.first.toUpperCase();
    final hasImage = imageUrl != null || imageBytes != null;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: PsBrand.vivid,
              boxShadow: [
                BoxShadow(
                  color: PsBrand.violet.withValues(alpha: .45),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: PsBrand.welcomeBackgroundMid,
              ),
              child: ClipOval(
                child: PsMediaFrame(
                  gradient: PsBrand.fallbackMedia,
                  imageUrl: imageUrl,
                  imageBytes: imageBytes,
                  radius: 0,
                  semanticLabel: trimmed.isEmpty ? null : trimmed,
                  child: hasImage
                      ? null
                      : Center(
                          child: initial.isEmpty
                              ? Icon(
                                  Icons.person_rounded,
                                  size: size * 0.45,
                                  color: Colors.white70,
                                )
                              : Text(
                                  initial,
                                  style: TextStyle(
                                    fontSize: size * 0.34,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                ),
              ),
            ),
          ),
          if (onEdit != null)
            Positioned(
              right: 0,
              bottom: 2,
              child: Semantics(
                button: true,
                label: editLabel ?? '',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onEdit,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: PsBrand.vivid,
                      border: Border.all(
                        color: PsBrand.welcomeBackgroundMid,
                        width: 2.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
