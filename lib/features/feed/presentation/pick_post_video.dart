import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/domain/video_edit.dart'
    hide maxPostVideo;
import 'package:playshop_app/features/media/data/media_repository.dart';
import 'package:video_player/video_player.dart';

const _maxBytes = 100 * 1024 * 1024; // à confirmer avec le serveur

/// Choisit une vidéo et refuse d'emblée celles qui sont trop longues ou
/// trop lourdes (le serveur revérifie).
/// Choisit une vidéo. Trop lourde : refusée ; trop longue : à découper.
Future<PostVideo?> pickPostVideo() async {
  final file = await ImagePicker().pickVideo(
    source: ImageSource.gallery,
    maxDuration: maxPostVideo,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.lengthInBytes > _maxBytes) {
    throw const VideoUploadException(VideoFailure.tooLarge);
  }
  final duration = await _duration(file.path);
  final long = duration != null && duration > maxPostVideo;
  return PostVideo(
    bytes: bytes,
    name: file.name,
    mime: file.mimeType ?? _mime(file.name),
    duration: duration,
    path: file.path,
    edit: long ? VideoEdit.initial(duration) : null,
  );
}

String _mime(String name) {
  final n = name.toLowerCase();
  if (n.endsWith('.mov')) return 'video/quicktime';
  if (n.endsWith('.webm')) return 'video/webm';
  return 'video/mp4';
}

/// Durée lue par le lecteur ; null si elle est illisible (le serveur jugera).
Future<Duration?> _duration(String path) async {
  final c = kIsWeb
      ? VideoPlayerController.networkUrl(Uri.parse(path))
      : VideoPlayerController.file(File(path));
  try {
    await c.initialize();
    return c.value.duration;
  } catch (_) {
    return null;
  } finally {
    await c.dispose();
  }
}
