import 'package:flutter/material.dart';
import 'package:playshop_app/features/feed/domain/video_edit.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Matrice de couleurs de l'aperçu (le serveur applique son équivalent).
List<double>? videoFilterMatrix(VideoFilter f) {
  const r = 0.2126, g = 0.7152, b = 0.0722;
  List<double> saturation(double s) => [
    (1 - s) * r + s,
    (1 - s) * g,
    (1 - s) * b,
    0,
    0,
    (1 - s) * r,
    (1 - s) * g + s,
    (1 - s) * b,
    0,
    0,
    (1 - s) * r,
    (1 - s) * g,
    (1 - s) * b + s,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
  return switch (f) {
    VideoFilter.none => null,
    VideoFilter.mono => saturation(0),
    VideoFilter.vivid => saturation(1.4),
    VideoFilter.warm => [
      1.1,
      0,
      0,
      0,
      10,
      0,
      1,
      0,
      0,
      0,
      0,
      0,
      .85,
      0,
      -5,
      0,
      0,
      0,
      1,
      0,
    ],
    VideoFilter.cool => [
      .9,
      0,
      0,
      0,
      -5,
      0,
      1,
      0,
      0,
      0,
      0,
      0,
      1.15,
      0,
      10,
      0,
      0,
      0,
      1,
      0,
    ],
  };
}

/// Vidéo sur toute la largeur (image entière : les positions des textes en
/// dépendent), avec filtre et textes qu'on déplace au doigt.
class StudioPreview extends StatelessWidget {
  const StudioPreview({
    super.key,
    required this.controller,
    required this.filter,
    required this.texts,
    required this.onMove,
    required this.onTap,
  });

  final VideoPlayerController? controller;
  final VideoFilter filter;
  final List<VideoText> texts;
  final void Function(int index, double x, double y) onMove;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    if (c == null || !c.value.isInitialized) {
      return const PsGlowBackground(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    // Sur le web, le filtre est posé en CSS (voir studio_web_filter_web.dart).
    final matrix = kIsWeb ? null : videoFilterMatrix(filter);

    return PsGlowBackground(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 72, 0, 230),
        child: Center(
          child: AspectRatio(
            aspectRatio: c.value.aspectRatio,
            child: LayoutBuilder(
              builder: (context, box) {
                Widget video = VideoPlayer(c);
                if (matrix != null) {
                  video = ColorFiltered(
                    colorFilter: ColorFilter.matrix(matrix),
                    child: video,
                  );
                }
                final w = box.maxWidth;
                final h = box.maxHeight;
                return Stack(
                  children: [
                    Positioned.fill(child: video),
                    for (var i = 0; i < texts.length; i++)
                      Positioned(
                        left: texts[i].x * w,
                        top: texts[i].y * h,
                        child: FractionalTranslation(
                          translation: const Offset(-.5, -.5),
                          child: GestureDetector(
                            onTap: () => onTap(i),
                            onPanUpdate: (d) => onMove(
                              i,
                              ((texts[i].x * w + d.delta.dx) / w).clamp(
                                0.0,
                                1.0,
                              ),
                              ((texts[i].y * h + d.delta.dy) / h).clamp(
                                0.0,
                                1.0,
                              ),
                            ),
                            child: Text(
                              texts[i].text,
                              style: TextStyle(
                                fontSize: h * .06,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                shadows: const [
                                  Shadow(blurRadius: 6, color: Colors.black87),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
