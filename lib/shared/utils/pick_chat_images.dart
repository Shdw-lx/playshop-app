import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Photos pour un message : galerie (plusieurs) ou appareil photo (une).
/// Renvoie une liste vide si on annule ou si la source n'est pas disponible.
Future<List<Uint8List>> pickChatImages({
  required bool camera,
  required int max,
}) async {
  if (max <= 0) return const [];
  final picker = ImagePicker();
  try {
    final List<XFile> files;
    if (camera || max == 1) {
      final f = await picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 72,
      );
      files = f == null ? const [] : [f];
    } else {
      files = await picker.pickMultiImage(
        maxWidth: 1080,
        imageQuality: 72,
        limit: max,
      );
    }
    return [for (final f in files.take(max)) await f.readAsBytes()];
  } catch (_) {
    return const [];
  }
}
