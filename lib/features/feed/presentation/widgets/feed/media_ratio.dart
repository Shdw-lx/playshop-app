import 'package:flutter/material.dart';

/// Donne au `builder` le format (largeur / hauteur) d'une image du réseau,
/// borné entre 3:4 (en hauteur) et 4:3 (en largeur). Tant qu'il est inconnu,
/// la carte est carrée. Le format est mémorisé par adresse : pas de saut quand
/// la carte revient à l'écran.
class MediaRatio extends StatefulWidget {
  const MediaRatio({super.key, required this.url, required this.builder});

  final String? url;
  final Widget Function(BuildContext context, double ratio) builder;

  static const _min = 0.75;
  static const _max = 1.33;
  static final Map<String, double> _known = {};

  @override
  State<MediaRatio> createState() => _MediaRatioState();
}

class _MediaRatioState extends State<MediaRatio> {
  double? _ratio;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    final r = (info.image.width / info.image.height).clamp(
      MediaRatio._min,
      MediaRatio._max,
    );
    MediaRatio._known[widget.url!] = r;
    if (mounted && r != _ratio) setState(() => _ratio = r);
  });

  void _resolve() {
    _stream?.removeListener(_listener);
    final url = widget.url;
    _ratio = url == null ? null : MediaRatio._known[url];
    if (url == null || _ratio != null) return;
    _stream = NetworkImage(url).resolve(ImageConfiguration.empty)
      ..addListener(_listener);
  }

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(MediaRatio old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) _resolve();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: widget.builder(context, _ratio ?? 1),
    );
  }
}
