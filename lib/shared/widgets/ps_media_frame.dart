import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/a11y/a11y.dart';
import 'package:playshop_app/shared/widgets/ps_lattice.dart';

/// Cadre média PlayShop. Le fond (dégradé + grillage animé) est TOUJOURS là :
/// - pas d'image : on voit ce fond ;
/// - image en cours de chargement : on voit ce fond, puis l'image apparaît
///   en fondu par-dessus (l'animation s'arrête alors) ;
/// - image en erreur : on garde le fond.
///
/// Image : soit [imageUrl] (réseau), soit [assetPath] (embarquée dans l'app).
class PsMediaFrame extends StatefulWidget {
  const PsMediaFrame({
    super.key,
    required this.gradient,
    this.imageUrl,
    this.assetPath,
    this.imageBytes,
    this.radius = 28,
    this.fit = BoxFit.cover,
    this.imageAlignment = Alignment.center,
    this.tint = 0,
    this.scrim = 0,
    this.semanticLabel,
    this.child,
  }) : assert(imageUrl == null || assetPath == null);

  final Gradient gradient;
  final String? imageUrl;
  final String? assetPath;

  /// Image déjà en mémoire (choisie sur l'appareil). Prioritaire sur le reste.
  final Uint8List? imageBytes;
  final double radius;
  final BoxFit fit;
  final Alignment imageAlignment;

  /// Voile de la couleur du dégradé sur l'image (0 à 0,5) : cohérence de palette.
  final double tint;

  /// Assombrissement progressif vers le bas (0 à 1) : lisibilité du contenu.
  final double scrim;

  final String? semanticLabel;

  /// Contenu superposé (carte offre, boutons, textes…).
  final Widget? child;

  @override
  State<PsMediaFrame> createState() => _PsMediaFrameState();
}

class _PsMediaFrameState extends State<PsMediaFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  bool _initialized = false;
  bool _reduceMotion = false;
  bool _imageReady = false;

  ImageProvider? get _provider {
    if (widget.imageBytes != null) return MemoryImage(widget.imageBytes!);
    if (widget.assetPath != null) return AssetImage(widget.assetPath!);
    if (widget.imageUrl != null) return NetworkImage(widget.imageUrl!);
    return null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = A11y.reduceMotion(context);
    if (_initialized && reduce == _reduceMotion) return;
    _initialized = true;
    _reduceMotion = reduce;
    if (reduce || _imageReady) {
      _ambient.stop();
    } else {
      _ambient.repeat();
    }
  }

  @override
  void didUpdateWidget(PsMediaFrame old) {
    super.didUpdateWidget(old);
    if (old.imageUrl != widget.imageUrl ||
        old.assetPath != widget.assetPath ||
        !identical(old.imageBytes, widget.imageBytes)) {
      _imageReady = false;
      if (!_reduceMotion) _ambient.repeat();
    }
  }

  void _markImageReady() {
    if (_imageReady) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _imageReady) return;
      _ambient.stop(); // l'image couvre le fond : inutile de l'animer
      setState(() => _imageReady = true);
    });
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  Widget _overlays() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.tint > 0)
          Opacity(
            opacity: widget.tint,
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: widget.gradient),
            ),
          ),
        if (widget.scrim > 0)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: widget.scrim),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final provider = _provider;

    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(decoration: BoxDecoration(gradient: widget.gradient)),
            ExcludeSemantics(
              child: CustomPaint(
                painter: LatticePainter(
                  time: _ambient,
                  spacing: 26,
                  fadeStart: 0,
                  fadeEnd: 0.02, // grillage visible sur toute la hauteur
                  lineColor: p.warm.withValues(alpha: 0.24),
                  glowColor: p.warm,
                  animate: !_reduceMotion && !_imageReady,
                ),
              ),
            ),
            if (provider != null) ...[
              Image(
                image: provider,
                fit: widget.fit,
                alignment: widget.imageAlignment,
                excludeFromSemantics: true,
                frameBuilder: (context, child, frame, syncLoaded) {
                  final loaded = syncLoaded || frame != null;
                  if (loaded) _markImageReady();
                  return AnimatedOpacity(
                    opacity: loaded ? 1 : 0,
                    duration: PsDurations.detail,
                    child: child,
                  );
                },
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _imageReady ? 1 : 0,
                  duration: PsDurations.detail,
                  child: _overlays(),
                ),
              ),
            ],
            if (widget.child != null) widget.child!,
          ],
        ),
      ),
    );
  }
}
