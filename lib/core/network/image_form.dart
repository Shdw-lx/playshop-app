import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Corps multipart pour envoyer une image (champ `file`).
FormData imageForm(Uint8List bytes) {
  final png = bytes.length > 3 && bytes[0] == 0x89 && bytes[1] == 0x50;
  return FormData.fromMap({
    'file': MultipartFile.fromBytes(
      bytes,
      filename: png ? 'image.png' : 'image.jpg',
      contentType: DioMediaType('image', png ? 'png' : 'jpeg'),
    ),
  });
}
