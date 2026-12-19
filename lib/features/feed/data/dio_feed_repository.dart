import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/features/feed/data/post_mapper.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/media/data/media_repository.dart';
import 'package:playshop_app/core/network/upload_progress.dart';

/// Implémentation RÉELLE : /v1/feed et /v1/posts.
class DioFeedRepository implements FeedRepository {
  DioFeedRepository(this._dio, this._media);

  final Dio _dio;
  final MediaRepository _media;

  static const _pageSize = 20;

  @override
  Future<FeedPage> feed({String? cursor}) => _page(ApiEndpoints.feed, cursor);

  @override
  Future<FeedPage> byUser(String userId, {String? cursor}) =>
      _page(ApiEndpoints.userPosts(userId), cursor);

  @override
  Future<FeedPage> byShop(String shopId, {String? cursor}) =>
      _page(ApiEndpoints.shopPosts(shopId), cursor);

  Future<FeedPage> _page(String path, String? cursor) async {
    final res = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {'size': _pageSize, 'cursor': ?cursor},
    );
    final data = res.data ?? const {};
    final next = data['nextCursor'];
    return FeedPage([
      for (final m in (data['items'] as List<dynamic>?) ?? const [])
        if (m is Map<String, dynamic>) postFromJson(m, _dio),
    ], next is String && next.isNotEmpty ? next : null);
  }

  @override
  Future<Post?> byId(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.post(id));
      final data = res.data;
      return data == null ? null : postFromJson(data, _dio);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<Post> create(
    PostDraft draft, {
    UploadProgress? onProgress,
    CancelToken? cancelToken,
  }) async {
    final video = draft.video;
    final mediaIds = video != null
        ? [
            (await _media.uploadVideo(
              bytes: video.bytes,
              name: video.name,
              mime: video.mime,
              start: video.edit == null
                  ? null
                  : video.edit!.clips.first.start.inMilliseconds / 1000,
              end: video.edit == null
                  ? null
                  : video.edit!.clips.first.end.inMilliseconds / 1000,
              edit: video.edit != null && !video.edit!.isSimple
                  ? jsonEncode(video.edit!.toJson())
                  : null,
              onProgress: onProgress,
              cancelToken: cancelToken,
            )).id,
          ]
        : draft.images.isEmpty
        ? const <String>[]
        : await _media.uploadImages(
            draft.images,
            onProgress: onProgress,
            cancelToken: cancelToken,
          );
    final text = draft.text.trim();
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.posts,
      data: {
        if (text.isNotEmpty) 'text': text,
        'mediaIds': mediaIds,
        'shopId': ?draft.shopId,
        'productId': ?draft.productId,
        'soundId': ?draft.soundId,
      },
      cancelToken: cancelToken,
    );
    return postFromJson(res.data ?? const {}, _dio);
  }

  @override
  Future<InteractionState> setLiked(String id, bool active) async {
    final url = ApiEndpoints.postLike(id);
    final res = active
        ? await _dio.put<Map<String, dynamic>>(url)
        : await _dio.delete<Map<String, dynamic>>(url);
    final d = res.data ?? const {};
    return InteractionState(
      active: d['active'] as bool? ?? active,
      count: (d['count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<void> delete(String id) async {
    await _dio.delete<void>(ApiEndpoints.post(id));
  }
}
