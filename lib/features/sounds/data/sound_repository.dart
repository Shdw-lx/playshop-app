import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/absolute_url.dart';
import 'package:playshop_app/features/sounds/domain/sound.dart';

/// /v1/sounds : importer un son, lister les miens.
class SoundRepository {
  SoundRepository(this._dio);

  final Dio _dio;

  Future<List<Sound>> mine() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/sounds/mine',
      queryParameters: {'size': 50},
    );
    return [
      for (final m in (res.data?['items'] as List<dynamic>?) ?? const [])
        if (m is Map<String, dynamic>) _sound(m),
    ];
  }

  /// Envoie le fichier puis attend (jusqu'à 2 min) que le serveur ait fini.
  Future<Sound> upload({
    required Uint8List bytes,
    required String name,
    required String title,
    required String artist,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/sounds',
      queryParameters: {
        'title': title,
        'artist': artist,
        'rightsConfirmed': true,
      },
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: name),
      }),
    );
    var sound = _sound(res.data ?? const {});
    for (var i = 0; i < 60 && sound.status == SoundStatus.processing; i++) {
      await Future<void>.delayed(const Duration(seconds: 2));
      final r = await _dio.get<Map<String, dynamic>>('/sounds/${sound.id}');
      sound = _sound(r.data ?? const {});
    }
    return sound;
  }

  Future<void> delete(String id) async {
    await _dio.delete<void>('/sounds/$id');
  }

  Sound _sound(Map<String, dynamic> m) {
    final url = m['url'];
    return Sound(
      id: m['id'] as String,
      title: (m['title'] as String?)?.trim() ?? '',
      artist: (m['artist'] as String?)?.trim() ?? '',
      url: url is String && url.isNotEmpty ? absoluteUrl(_dio, url) : null,
      status: switch (m['status']) {
        'READY' => SoundStatus.ready,
        'FAILED' => SoundStatus.failed,
        _ => SoundStatus.processing,
      },
      durationMs: (m['durationMs'] as num?)?.toInt(),
    );
  }
}
