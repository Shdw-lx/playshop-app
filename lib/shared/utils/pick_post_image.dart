import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Choisit une photo dans la galerie pour une publication.
Future<Uint8List?> pickPostImage() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1080,
    imageQuality: 72,
  );
  return file?.readAsBytes();
}
