import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Vidéo nette, centrée ; si elle ne remplit pas l'écran, la même vidéo
/// floutée occupe tout le fond (web : l'image d'aperçu floutée).
class VideoStage extends StatelessWidget {
  const VideoStage({super.key, required this.controller, this.poster});

  final VideoPlayerController controller;
  final String? poster;

  @override
  Widget build(BuildContext context) {
    final size = controller.value.size;
    return LayoutBuilder(
      builder: (context, box) {
        final screen = box.maxWidth / box.maxHeight;
        final fills = (controller.value.aspectRatio - screen).abs() < .03;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (!fills) ...[
              ClipRect(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: 28,
                    sigmaY: 28,
                    tileMode: TileMode.mirror,
                  ),
                  child: kIsWeb
                      ? (poster == null
                            ? const SizedBox.expand()
                            : Image.network(poster!, fit: BoxFit.cover))
                      : FittedBox(
                          fit: BoxFit.cover,
                          clipBehavior: Clip.hardEdge,
                          child: SizedBox(
                            width: size.width,
                            height: size.height,
                            child: VideoPlayer(controller),
                          ),
                        ),
                ),
              ),
              const ColoredBox(color: PsColors.black40),
            ],
            Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Pastille de verre « ▷ 0:24 » en haut à gauche (maquette I1).
class VideoDurationPill extends StatelessWidget {
  const VideoDurationPill({super.key, required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final s = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: PsColors.surfaceGlass,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PsColors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          const Icon(Icons.play_arrow_outlined, size: 16, color: Colors.white),
          Text(
            '${duration.inMinutes}:$s',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bouton rond de verre (son activé / coupé).
class VideoSoundButton extends StatelessWidget {
  const VideoSoundButton({
    super.key,
    required this.muted,
    required this.label,
    required this.onTap,
  });

  final bool muted;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkResponse(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: PsColors.surfaceGlass,
          border: Border.all(color: PsColors.white10),
        ),
        child: Icon(
          muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          size: 20,
          color: Colors.white,
        ),
      ),
    ),
  );
}
