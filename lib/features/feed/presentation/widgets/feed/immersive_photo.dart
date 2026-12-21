import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Photo de la visionneuse : plein cadre si elle est en hauteur,
/// entière sur un fond flouté si elle est en largeur.
class ImmersivePhoto extends StatefulWidget {
  const ImmersivePhoto({super.key, required this.url});

  final String url;

  /// Au-delà (largeur / hauteur), la photo est affichée entière.
  static const _fullBelow = 0.7;

  @override
  State<ImmersivePhoto> createState() => _ImmersivePhotoState();
}

class _ImmersivePhotoState extends State<ImmersivePhoto> {
  double? _ratio;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    final r = info.image.width / info.image.height;
    if (mounted && r != _ratio) setState(() => _ratio = r);
  });

  void _resolve() {
    _stream?.removeListener(_listener);
    _stream = NetworkImage(widget.url).resolve(ImageConfiguration.empty)
      ..addListener(_listener);
  }

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(ImmersivePhoto old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) {
      _ratio = null;
      _resolve();
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.url;
    final ratio = _ratio;
    Widget image(BoxFit fit) => Image.network(
      url,
      fit: fit,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );

    if (ratio == null || ratio <= ImmersivePhoto._fullBelow) {
      return SizedBox.expand(child: image(BoxFit.cover));
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: image(BoxFit.cover),
        ),
        const ColoredBox(color: PsColors.black40),
        Center(child: image(BoxFit.contain)),
      ],
    );
  }
}
