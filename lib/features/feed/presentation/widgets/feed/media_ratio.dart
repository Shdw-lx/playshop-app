import 'package:flutter/material.dart';

/// Donne au `builder` le format (largeur / hauteur) d'une image du réseau,
/// borné entre [minRatio] (en hauteur) et 4:3 (en largeur). Tant qu'il est
/// inconnu, la carte est carrée. Le format est mémorisé par adresse : pas de
/// saut quand la carte revient à l'écran.
class MediaRatio extends StatefulWidget {
  const MediaRatio({
    super.key,
    required this.url,
    required this.builder,
    this.minRatio = 0.75,
    this.maxRatio = 1.33,
  });

  final String? url;
  final Widget Function(BuildContext context, double ratio) builder;

  /// Plus petit format accepté : 0.75 pour une photo, 0.56 (9:16) pour une
  /// vidéo verticale.
  final double minRatio;
  final double maxRatio;

  static final Map<String, double> _known = {};

  @override
  State<MediaRatio> createState() => _MediaRatioState();
}

class _MediaRatioState extends State<MediaRatio> {
  double? _ratio;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    final r = info.image.width / info.image.height;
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
    final ratio = (_ratio ?? 1).clamp(widget.minRatio, widget.maxRatio);
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: widget.builder(context, ratio),
    );
  }
}
