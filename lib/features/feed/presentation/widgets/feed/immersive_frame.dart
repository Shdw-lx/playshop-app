import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_photo.dart';

/// Média plein écran + voiles + colonne d'actions + légende.
/// La colonne d'actions est juste au-dessus de la légende (maquette 08).
class ImmersiveFrame extends StatelessWidget {
  const ImmersiveFrame({
    super.key,
    required this.media,
    required this.rail,
    required this.caption,
  });

  final Widget media;
  final Widget rail;
  final Widget caption;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        media,
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x00000000),
                  Color(0x00000000),
                  Color(0xCC000000),
                ],
                stops: [0, .2, .45, 1],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              6,
              28 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  // Même axe vertical que le bouton « … » du pied (48 px) :
                  // la colonne fait 64 px, on la décale de (64 − 48) / 2.
                  child: Transform.translate(
                    offset: const Offset(8, 0),
                    child: rail,
                  ),
                ),
                const SizedBox(height: 14),
                caption,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Photo en plein cadre. Pas de fond animé derrière une vraie photo : ça
/// évite tout clignotement quand la page se reconstruit.
class ImmersiveMedia extends StatelessWidget {
  const ImmersiveMedia({super.key, required this.id, this.bytes, this.url});

  final String id;
  final Uint8List? bytes;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final gradients = PsBrand.mediaGradients;
    final gradient = gradients[id.hashCode.abs() % gradients.length];
    final data = bytes;
    final photo = url;
    if (data == null && photo == null) {
      return PsMediaFrame(gradient: gradient, radius: 0);
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
        if (data != null)
          Image.memory(data, fit: BoxFit.cover, gaplessPlayback: true)
        else
          ImmersivePhoto(url: photo!),
      ],
    );
  }
}
