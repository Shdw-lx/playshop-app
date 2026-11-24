import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/network/image_form.dart';

enum VideoFailure { tooLong, tooLarge, unsupported, failed, timeout }

class VideoUploadException implements Exception {
  const VideoUploadException(this.failure);
  final VideoFailure failure;
}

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

  /// Envoie une vidéo (le serveur la traite en arrière-plan) puis attend
  /// qu'elle soit prête.
  Future<UploadedMedia> uploadVideo({
    required Uint8List bytes,
    required String name,
    required String mime,
    double? start,
    double? end,
    String? edit,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/media/videos',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(
            bytes,
            filename: name,
            contentType: DioMediaType.parse(mime),
          ),
          'start': ?start,
          'end': ?end,
          'edit': edit,
        }),
        options: Options(
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
      );
      var m = res.data ?? const <String, dynamic>{};
      for (var i = 0; i < 90; i++) {
        final status = (m['status'] as String? ?? '').toUpperCase();
        final url = m['url'] as String? ?? '';
        if (status.contains('FAIL') || status.contains('ERROR')) {
          throw const VideoUploadException(VideoFailure.failed);
        }
        const waiting = {'PROCESSING', 'PENDING', 'QUEUED', 'UPLOADED'};
        if (!waiting.contains(status) && url.isNotEmpty) {
          return UploadedMedia(id: m['id'] as String, url: _absolute(url));
        }
        await Future<void>.delayed(const Duration(seconds: 2));
        final r = await _dio.get<Map<String, dynamic>>('/media/${m['id']}');
        m = r.data ?? const <String, dynamic>{};
      }
      throw const VideoUploadException(VideoFailure.timeout);
    } on DioException catch (e) {
      if (e.response == null) rethrow; // coupure réseau : message habituel
      final data = e.response?.data;
      final code = data is Map ? data['code'] : null;
      throw VideoUploadException(switch (code) {
        'VIDEO_TOO_LONG' => VideoFailure.tooLong,
        'FILE_TOO_LARGE' || 'VIDEO_TOO_LARGE' => VideoFailure.tooLarge,
        'UNSUPPORTED_VIDEO' || 'INVALID_VIDEO' => VideoFailure.unsupported,
        _ => VideoFailure.failed,
      });
    }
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
