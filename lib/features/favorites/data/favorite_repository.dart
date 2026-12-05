import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/features/favorites/domain/favorite_collection.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';

/// Implémentation RÉELLE : /v1/favorites, /v1/collections, favori d'une offre
/// (/products/{id}/favorite) et sauvegarde d'une publication (/posts/{id}/save).
class FavoriteRepository {
  FavoriteRepository(this._dio);

  final Dio _dio;

  static const _pageSize = 50;
  static const _maxPages = 20;

  /// Tous les favoris, du plus récent au plus ancien (clés « offer:1 »).
  Future<List<String>> keys() => _allKeys(ApiEndpoints.favorites);

  /// Les éléments d'une collection, du plus récent au plus ancien.
  Future<List<String>> collectionKeys(String id) =>
      _allKeys(ApiEndpoints.collectionItems(id));

  Future<List<String>> _allKeys(String path) async {
    final keys = <String>[];
    String? cursor;
    for (var i = 0; i < _maxPages; i++) {
      final res = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {'size': _pageSize, 'cursor': ?cursor},
      );
      final data = res.data ?? const {};
      for (final m in (data['items'] as List<dynamic>?) ?? const []) {
        final key = m is Map<String, dynamic> ? _keyOf(m) : null;
        if (key != null) keys.add(key);
      }
      final next = data['nextCursor'];
      if (next is! String || next.isEmpty) break;
      cursor = next;
    }
    return keys;
  }

  /// Une ligne FavoriteItemResponse porte soit `post`, soit `offer`.
  static String? _keyOf(Map<String, dynamic> item) {
    final post = item['post'];
    if (post is Map<String, dynamic> && post['id'] is String) {
      return FavoriteRef.post(post['id'] as String).key;
    }
    final offer = item['offer'];
    if (offer is Map<String, dynamic> && offer['id'] is String) {
      return FavoriteRef.offer(offer['id'] as String).key;
    }
    return null;
  }

  Future<void> setFavorite(FavoriteRef item, bool on) async {
    final url = item.kind == FavoriteKind.offer
        ? ApiEndpoints.productFavorite(item.id)
        : ApiEndpoints.postSave(item.id);
    if (on) {
      await _dio.put<void>(url);
    } else {
      await _dio.delete<void>(url);
    }
  }

  Future<List<FavoriteCollection>> collections() async {
    final res = await _dio.get<List<dynamic>>(ApiEndpoints.collections);
    return [
      for (final m in res.data ?? const [])
        if (m is Map<String, dynamic>) FavoriteCollection.fromServer(m),
    ];
  }

  Future<FavoriteCollection> createCollection(String name) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.collections,
      data: {'name': name},
    );
    return FavoriteCollection.fromServer(res.data ?? const {});
  }

  Future<void> deleteCollection(String id) async {
    await _dio.delete<void>(ApiEndpoints.collection(id));
  }

  Future<void> setInCollection(String id, FavoriteRef item, bool on) async {
    final url = ApiEndpoints.collectionItem(id, item.apiType, item.id);
    if (on) {
      await _dio.put<void>(url);
    } else {
      await _dio.delete<void>(url);
    }
  }
}
