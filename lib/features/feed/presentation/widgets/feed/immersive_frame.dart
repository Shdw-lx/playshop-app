import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_photo.dart';

/// Média plein écran + voiles + colonne d'actions + légende (maquette I1).
/// La colonne d'actions est à droite, centrée dans la hauteur ; la légende
/// est en bas. [lead] (avatar de l'auteur) se pose au-dessus de la colonne.
class ImmersiveFrame extends StatelessWidget {
  const ImmersiveFrame({
    super.key,
    required this.media,
    required this.rail,
    required this.caption,
    this.lead,
  });

  final Widget media;
  final Widget rail;
  final Widget caption;
  final Widget? lead;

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
                  Color(0x80000000),
                  Color(0x00000000),
                  Color(0x00000000),
                  Color(0xD9000000),
                ],
                stops: [0, .15, .5, 1],
              ),
            ),
          ),
        ),
        Align(
          alignment: const Alignment(1, -.13),
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 24,
              children: [?lead, rail],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              (MediaQuery.viewPaddingOf(context).bottom < 24.0
                      ? 24.0
                      : MediaQuery.viewPaddingOf(context).bottom) +
                  48,
            ),
            child: caption,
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
