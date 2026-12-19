import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:image/image.dart' as img;

class _Raw {
  const _Raw(this.rgba, this.width, this.height);
  final Uint8List rgba;
  final int width;
  final int height;
}

Uint8List _encode(_Raw r) => img.encodeJpg(
  img.Image.fromBytes(
    width: r.width,
    height: r.height,
    bytes: r.rgba.buffer,
    numChannels: 4,
  ),
  quality: 88,
);

/// Photographie le cadre (recadrage + filtre déjà appliqués) et l'encode
/// en JPEG hors du thread principal, 1440 px de large au plus.
Future<Uint8List> captureJpeg(GlobalKey key, {double maxWidth = 1440}) async {
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ratio = (maxWidth / box.size.width).clamp(1.0, 6.0);
  final image = await box.toImage(pixelRatio: ratio);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final raw = _Raw(data!.buffer.asUint8List(), image.width, image.height);
  image.dispose();
  return compute(_encode, raw);
}

/// Rapport largeur / hauteur d'une image encodée (PNG, JPEG…).
Future<double> imageRatio(Uint8List bytes) async {
  final image = await decodeImageFromList(bytes);
  final ratio = image.width / image.height;
  image.dispose();
  return ratio;
}
