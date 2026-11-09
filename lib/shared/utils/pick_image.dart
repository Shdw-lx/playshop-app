import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

enum ProfileImageKind { avatar, banner }

final _picker = ImagePicker();

Future<Uint8List?> pickProfileImage(ProfileImageKind kind) async {
  final banner = kind == ProfileImageKind.banner;
  final file = await _picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: banner ? 1280 : 512,
    maxHeight: banner ? 720 : 512,
    imageQuality: 82,
  );

  if (file == null) return null;
  return file.readAsBytes();
}
