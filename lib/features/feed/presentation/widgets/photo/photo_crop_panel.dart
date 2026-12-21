import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_editor_tools.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_filters.dart';

const _muted = PsColors.textSecondary;
const _violet = PsColors.accent;

/// Outil Recadrer : curseur de zoom (au cas où on ne peut pas pincer) et
/// choix du format. Le zoom se fait autour du centre du cadre.
class PhotoCropPanel extends StatelessWidget {
  const PhotoCropPanel({
    super.key,
    required this.ratio,
    required this.onRatio,
    required this.view,
    required this.frameKey,
  });

  final PhotoRatio ratio;
  final ValueChanged<PhotoRatio> onRatio;
  final TransformationController view;
  final GlobalKey frameKey;

  void _zoom(double z) {
    final size = frameKey.currentContext?.size;
    if (size == null) return;
    view.value = Matrix4.diagonal3Values(z, z, 1)
      ..setTranslationRaw(
        size.width / 2 * (1 - z),
        size.height / 2 * (1 - z),
        0,
      );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 6,
      children: [
        SizedBox(
          height: 32,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.zoom_out_rounded, size: 20, color: _muted),
                Expanded(
                  child: ValueListenableBuilder<Matrix4>(
                    valueListenable: view,
                    builder: (_, m, _) => Slider(
                      value: m.getMaxScaleOnAxis().clamp(1.0, 4.0),
                      min: 1,
                      max: 4,
                      activeColor: _violet,
                      inactiveColor: PsColors.white20,
                      onChanged: _zoom,
                    ),
                  ),
                ),
                const Icon(Icons.zoom_in_rounded, size: 20, color: _muted),
              ],
            ),
          ),
        ),
        Expanded(
          child: PhotoRatioBar(ratio: ratio, onRatio: onRatio),
        ),
      ],
    );
  }
}
