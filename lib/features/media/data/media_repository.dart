import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/network/image_form.dart';
import 'package:playshop_app/core/network/upload_progress.dart';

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

  Future<UploadedMedia> uploadImage(
    Uint8List bytes, {
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/media/images',
      data: imageForm(bytes),
      onSendProgress: onSendProgress,
      cancelToken: cancelToken,
    );
    final data = res.data ?? const {};
    return UploadedMedia(
      id: data['id'] as String,
      url: _absolute(data['url'] as String? ?? ''),
    );
  }

  /// Envoie plusieurs images dans l'ordre et renvoie leurs identifiants.
  Future<List<String>> uploadImages(
    List<Uint8List> images, {
    UploadProgress? onProgress,
    CancelToken? cancelToken,
  }) async {
    final ids = <String>[];
    for (var i = 0; i < images.length; i++) {
      final media = await uploadImage(
        images[i],
        cancelToken: cancelToken,
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call((i + sent / total) / images.length);
        },
      );
      ids.add(media.id);
    }
    return ids;
  }

  Future<UploadedMedia> uploadVideo({
    required Uint8List bytes,
    required String name,
    required String mime,
    double? start,
    double? end,
    String? edit,
    UploadProgress? onProgress,
    CancelToken? cancelToken,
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
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
        cancelToken: cancelToken,
        options: Options(
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
      );
      onProgress?.call(null); // envoyé : le serveur traite la vidéo
      var m = res.data ?? const <String, dynamic>{};
      for (var i = 0; i < 90; i++) {
        if (cancelToken?.isCancelled ?? false) {
          throw DioException.requestCancelled(
            requestOptions: RequestOptions(path: '/media/videos'),
            reason: cancelToken?.cancelError?.message,
          );
        }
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
        final r = await _dio.get<Map<String, dynamic>>(
          '/media/${m['id']}',
          cancelToken: cancelToken,
        );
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
