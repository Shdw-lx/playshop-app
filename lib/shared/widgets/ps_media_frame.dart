import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/a11y/a11y.dart';
import 'package:playshop_app/shared/widgets/ps_lattice.dart';

/// Cadre média PlayShop. Le fond (dégradé + grillage animé) est TOUJOURS là :
/// - pas d'image : on voit ce fond ;
/// - image en cours de téléchargement : on voit ce fond, puis l'image apparaît
///   en fondu par-dessus ;
/// - image en erreur : on garde le fond.
class PsMediaFrame extends StatefulWidget {
  const PsMediaFrame({
    super.key,
    required this.gradient,
    this.imageUrl,
    this.radius = 28,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.child,
  });

  final Gradient gradient;
  final String? imageUrl;
  final double radius;
  final BoxFit fit;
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _reduceMotion = A11y.reduceMotion(context);
    if (!_reduceMotion) _ambient.repeat();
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

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final url = widget.imageUrl;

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
            if (url != null)
              Image.network(
                url,
                fit: widget.fit,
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
            if (widget.child != null) widget.child!,
          ],
        ),
      ),
    );
  }
}
