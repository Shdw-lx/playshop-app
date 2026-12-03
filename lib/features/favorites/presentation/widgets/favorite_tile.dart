import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_frame.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Une case de « Mes favoris » : photo, titre et prix éventuel.
/// `url` pour une offre (serveur), `bytes` pour une publication (locale).
class FavoriteTile extends StatelessWidget {
  const FavoriteTile({
    super.key,
    required this.seed,
    required this.title,
    required this.onTap,
    this.onLongPress,
    this.bytes,
    this.url,
    this.subtitle,
  });

  final String seed;
  final String title;
  final String? subtitle;
  final Uint8List? bytes;
  final String? url;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  Widget _media() {
    if (url == null) return ImmersiveMedia(id: seed, bytes: bytes);
    final gradients = PsBrand.mediaGradients;
    return PsMediaFrame(
      gradient: gradients[seed.hashCode.abs() % gradients.length],
      imageUrl: url,
      radius: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: subtitle == null ? title : '$title, $subtitle',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _media(),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xCC000000)],
                  stops: [.45, 1],
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: PsBrand.amber,
                      ),
                    ),
                ],
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: onTap, onLongPress: onLongPress),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
