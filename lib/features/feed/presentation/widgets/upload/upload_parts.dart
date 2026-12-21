import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/features/feed/domain/upload_job.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _violet = PsColors.accent;
const _blue = PsColors.accentBlue;

/// Verre un peu plus clair que les cartes : rgba(43,45,55,.58).
const uploadFill = PsColors.surfaceRaisedGlass;
const uploadLine = PsColors.white10;

/// Miniature : première photo, sinon une vignette de couleur.
class UploadThumb extends StatelessWidget {
  const UploadThumb({
    super.key,
    required this.job,
    required this.size,
    required this.radius,
  });

  final UploadJob job;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photo = job.images.firstOrNull;
    final video = job.isVideo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: photo != null
            ? Image.memory(
                photo,
                fit: BoxFit.cover,
                cacheWidth: (size * 3).round(),
                gaplessPlayback: true,
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: video
                        ? const [PsColors.warm, PsColors.amberDeep]
                        : const [_violet, _blue],
                  ),
                ),
                child: Icon(
                  video ? Icons.play_arrow_rounded : Icons.notes_rounded,
                  color: Colors.white,
                  size: size * .5,
                ),
              ),
      ),
    );
  }
}

/// Barre de progression de 5 px (indéterminée si [value] est null).
class UploadBar extends StatelessWidget {
  const UploadBar({super.key, this.value});
  final double? value;

  @override
  Widget build(BuildContext context) {
    final v = value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 5,
        child: v == null
            ? const LinearProgressIndicator(
                backgroundColor: PsColors.white14,
                color: _violet,
              )
            : Stack(
                children: [
                  const Positioned.fill(
                    child: ColoredBox(color: PsColors.white14),
                  ),
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: v.clamp(0.0, 1.0),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [_violet, _blue]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Bouton pilule : plein (dégradé) ou en verre.
class UploadPill extends StatelessWidget {
  const UploadPill({
    super.key,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.width = 76,
    this.height = 32,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: filled
                ? const LinearGradient(colors: [_violet, _blue])
                : null,
            color: filled ? null : PsColors.surfaceGlass,
            border: filled ? null : Border.all(color: PsColors.white12),
          ),
          child: Center(
            child: Text(
              label,
              style: PsText.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: PsColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
