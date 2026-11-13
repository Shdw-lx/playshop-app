import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Avatar rond avec anneau dégradé ; initiale si pas de photo.
class FeedAvatar extends StatelessWidget {
  const FeedAvatar({
    super.key,
    required this.name,
    this.bytes,
    this.url,
    this.size = 44,
  });

  final String name;
  final Uint8List? bytes;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? ''
        : trimmed.characters.first.toUpperCase();
    final hasImage = bytes != null || url != null;

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: PsBrand.vivid,
        boxShadow: [
          BoxShadow(
            color: PsBrand.violet.withValues(alpha: .45),
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipOval(
        child: PsMediaFrame(
          gradient: PsBrand.fallbackMedia,
          imageUrl: url,
          imageBytes: bytes,
          radius: 0,
          child: hasImage
              ? null
              : Center(
                  child: initial.isEmpty
                      ? Icon(
                          Icons.person_rounded,
                          size: size * .45,
                          color: Colors.white70,
                        )
                      : Text(
                          initial,
                          style: TextStyle(
                            fontSize: size * .38,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                ),
        ),
      ),
    );
  }
}
