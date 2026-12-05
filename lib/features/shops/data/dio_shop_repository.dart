import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/core/network/image_form.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';

/// Implémentation RÉELLE : /v1/shops et /v1/shop-categories.
class DioShopRepository implements ShopRepository {
  DioShopRepository(this._dio);
  final Dio _dio;

  static const _statuses = {
    'DRAFT': ShopStatus.draft,
    'PENDING_VERIFICATION': ShopStatus.pendingVerification,
    'ACTIVE': ShopStatus.active,
    'RESTRICTED': ShopStatus.restricted,
    'SUSPENDED': ShopStatus.suspended,
    'CLOSED': ShopStatus.closed,
  };
  static const _kinds = {
    'PRODUCTS': ShopKind.products,
    'SERVICES': ShopKind.services,
    'MIXED': ShopKind.mixed,
  };

  @override
  Future<List<Shop>> myShops() async {
    final res = await _dio.get<List<dynamic>>(ApiEndpoints.myShops);
    return [
      for (final m in res.data ?? const [])
        if (m is Map<String, dynamic>) _shop(m, mine: true),
    ];
  }

  @override
  Future<Shop?> byId(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.shop(id));
      final data = res.data;
      return data == null ? null : _shop(data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<Shop> create(ShopDraft d) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.shops,
      data: {'type': d.kind.name.toUpperCase(), ..._fields(d)},
    );
    return _shop(res.data ?? const {}, mine: true);
  }

  @override
  Future<Shop> update(String id, ShopDraft d) async {
    final res = await _dio.put<Map<String, dynamic>>(
      ApiEndpoints.shop(id),
      data: _fields(d),
    );
    return _shop(res.data ?? const {}, mine: true);
  }

  @override
  Future<Shop> uploadLogo(String id, Uint8List bytes) =>
      _image(ApiEndpoints.shopLogo(id), bytes);

  @override
  Future<Shop> deleteLogo(String id) => _image(ApiEndpoints.shopLogo(id), null);

  @override
  Future<Shop> uploadCover(String id, Uint8List bytes) =>
      _image(ApiEndpoints.shopCover(id), bytes);

  @override
  Future<Shop> deleteCover(String id) =>
      _image(ApiEndpoints.shopCover(id), null);

  @override
  Future<Shop> submit(String id) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.shopSubmit(id),
    );
    return _shop(res.data ?? const {}, mine: true);
  }

  @override
  Future<void> deleteDraft(String id) async {
    await _dio.delete<void>(ApiEndpoints.shop(id));
  }

  @override
  Future<List<ShopCategory>> categories() async {
    final res = await _dio.get<List<dynamic>>(ApiEndpoints.shopCategories);
    return [
      for (final m in res.data ?? const [])
        if (m is Map<String, dynamic>) _category(m),
    ];
  }

  /// Champs communs à la création et à la modification. Description et
  /// quartier sont toujours envoyés : vide = effacé.
  Map<String, Object> _fields(ShopDraft d) => {
    'name': d.name.trim(),
    'categoryId': d.category.id,
    'city': d.city.trim(),
    'country': d.country.trim(),
    'description': d.description.trim(),
    'neighbourhood': d.area.trim(),
  };

  Future<Shop> _image(String path, Uint8List? bytes) async {
    final res = bytes == null
        ? await _dio.delete<Map<String, dynamic>>(path)
        : await _dio.post<Map<String, dynamic>>(path, data: imageForm(bytes));
    return _shop(res.data ?? const {}, mine: true);
  }

  ShopCategory _category(Map<String, dynamic> m) => ShopCategory(
    id: m['id'] as String,
    name: _str(m['name']) ?? '',
    slug: _str(m['slug']) ?? '',
  );

  Shop _shop(Map<String, dynamic> m, {bool mine = false}) {
    final cat = m['category'];
    final status = _statuses[m['status']] ?? ShopStatus.draft;
    return Shop(
      id: m['id'] as String,
      name: _str(m['name']) ?? '',
      kind: _kinds[m['type']] ?? ShopKind.mixed,
      status: status,
      verified: status == ShopStatus.active,
      category: cat is Map<String, dynamic> ? _category(cat) : null,
      description: _str(m['description']),
      city: _str(m['city']),
      area: _str(m['neighbourhood']),
      country: _str(m['country']),
      logoUrl: _url(m['logoUrl']),
      bannerUrl: _url(m['coverUrl']),
      isMine: mine,
      createdAt: DateTime.tryParse(_str(m['createdAt']) ?? ''),
      followerCount: (m['followerCount'] as num?)?.toInt() ?? 0,
      offerCount: (m['offerCount'] as num?)?.toInt() ?? 0,
      rating: (m['rating'] as num?)?.toDouble(),
      missingFields: [
        for (final f in (m['missingFields'] as List<dynamic>? ?? const []))
          if (f is String) f,
      ],
    );
  }

  /// Le serveur peut renvoyer un chemin relatif (/media/...).
  String? _url(Object? value) {
    final s = _str(value);
    if (s == null) return null;
    if (s.startsWith('http')) return s;
    final origin = Uri.parse(_dio.options.baseUrl).origin;
    return '$origin${s.startsWith('/') ? '' : '/'}$s';
  }

  String? _str(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }
}
