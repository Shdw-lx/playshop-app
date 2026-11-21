import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/network/image_form.dart';

/// Une image déjà envoyée au serveur.
class UploadedMedia {
  const UploadedMedia({required this.id, required this.url});
  final String id;
  final String url;
}

/// Envoi des médias (`/v1/media/images`). Les offres et les publications
/// ne portent ensuite que les `id` (3 images maximum).
class MediaRepository {
  MediaRepository(this._dio);
  final Dio _dio;

  Future<UploadedMedia> uploadImage(Uint8List bytes) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/media/images',
      data: imageForm(bytes),
    );
    final data = res.data ?? const {};
    return UploadedMedia(
      id: data['id'] as String,
      url: _absolute(data['url'] as String? ?? ''),
    );
  }

  /// Envoie plusieurs images dans l'ordre et renvoie leurs identifiants.
  Future<List<String>> uploadImages(List<Uint8List> images) async {
    final ids = <String>[];
    for (final bytes in images) {
      ids.add((await uploadImage(bytes)).id);
    }
    return ids;
  }

  String _absolute(String url) {
    if (url.isEmpty || url.startsWith('http')) return url;
    final origin = Uri.parse(_dio.options.baseUrl).origin;
    return '$origin${url.startsWith('/') ? '' : '/'}$url';
  }
}

final mediaRepositoryProvider = Provider<MediaRepository>(
  (ref) => MediaRepository(ref.watch(dioProvider)),
);
