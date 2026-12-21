import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/core/network/upload_progress.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/media/data/media_repository.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';

/// Implémentation RÉELLE : /v1/products, /v1/discover/offers.
/// Pour l'instant on lit la première page (50 offres) ; la pagination par
/// curseur viendra avec le fil.
class DioOfferRepository implements OfferRepository {
  DioOfferRepository(this._dio, this._media, this._shops);

  final Dio _dio;
  final MediaRepository _media;
  final ShopRepository _shops;

  static const _pageSize = 50;
  static const _kindToApi = {
    OfferKind.product: 'PRODUCT',
    OfferKind.service: 'SERVICE',
    OfferKind.gastronomy: 'FOOD',
  };
  static const _kinds = {
    'PRODUCT': OfferKind.product,
    'SERVICE': OfferKind.service,
    'FOOD': OfferKind.gastronomy,
  };
  static const _statusToApi = {
    OfferStatus.available: 'AVAILABLE',
    OfferStatus.temporarilyUnavailable: 'TEMPORARILY_UNAVAILABLE',
    OfferStatus.outOfStock: 'OUT_OF_STOCK',
    OfferStatus.archived: 'ARCHIVED',
  };
  static const _statuses = {
    'AVAILABLE': OfferStatus.available,
    'TEMPORARILY_UNAVAILABLE': OfferStatus.temporarilyUnavailable,
    'OUT_OF_STOCK': OfferStatus.outOfStock,
    'ARCHIVED': OfferStatus.archived,
  };
  static const _currencies = {
    'XAF': OfferCurrency.xaf,
    'EUR': OfferCurrency.eur,
    'CAD': OfferCurrency.cad,
  };

  @override
  Future<List<Offer>> search(OfferQuery query) async {
    final text = query.text.trim();
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.discoverOffers,
      queryParameters: {
        if (query.kind != null) 'kind': _kindToApi[query.kind],
        if (text.isNotEmpty) 'q': text,
        'size': _pageSize,
      },
    );
    return _items(res.data);
  }

  @override
  Future<Offer?> byId(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.product(id),
      );
      final data = res.data;
      return data == null ? null : _offer(data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<List<Offer>> byShop(String shopId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.shopProducts(shopId),
      queryParameters: {'size': _pageSize},
    );
    return _items(res.data);
  }

  @override
  Future<List<Offer>> mine() async {
    final shops = await _shops.myShops();
    final lists = await Future.wait([for (final s in shops) byShop(s.id)]);
    return [for (final l in lists) ...l]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Offer> create(
    OfferDraft d, {
    UploadProgress? onProgress,
    CancelToken? cancelToken,
  }) async {
    final mediaIds = await _media.uploadImages(
      d.photos,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.products,
      cancelToken: cancelToken,
      data: {
        'shopId': d.shopId,
        'kind': _kindToApi[d.kind],
        'name': d.name.trim(),
        'category': d.category.trim(),
        'price': d.price,
        // Le serveur accepte 12 variantes de 40 caractères au plus.
        'variants': [
          for (final s in d.sizes.take(12))
            s.length > 40 ? s.substring(0, 40) : s,
        ],
        'trackStock': d.trackStock,
        if (d.trackStock && d.stockQuantity != null)
          'stockQuantity': d.stockQuantity,
        'mediaIds': mediaIds,
        // Le serveur publie l'annonce de l'offre dans le fil à la création.
        'announce': true,
      },
    );
    return _offer(res.data ?? const {});
  }

  @override
  Future<Offer> setStatus(String id, OfferStatus status) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      ApiEndpoints.product(id),
      data: {'status': _statusToApi[status]},
    );
    return _offer(res.data ?? const {});
  }

  @override
  Future<void> delete(String id) async {
    await _dio.delete<void>(ApiEndpoints.product(id));
  }

  List<Offer> _items(Map<String, dynamic>? page) => [
    for (final m in (page?['items'] as List<dynamic>?) ?? const [])
      if (m is Map<String, dynamic>) _offer(m),
  ];

  Offer _offer(Map<String, dynamic> m) {
    final media = m['media'];
    return Offer(
      id: m['id'] as String,
      shopId: m['shopId'] as String,
      shopName: _str(m['shopName']) ?? '',
      kind: _kinds[m['kind']] ?? OfferKind.product,
      name: _str(m['name']) ?? '',
      category: _str(m['category']),
      description: _str(m['description']),
      price: (m['price'] as num?)?.toInt() ?? 0,
      currency: _currencies[m['currency']] ?? OfferCurrency.xaf,
      sizes: [
        for (final v in (m['variants'] as List<dynamic>?) ?? const [])
          if (v is String) v,
      ],
      trackStock: m['trackStock'] as bool? ?? false,
      stockQuantity: (m['stockQuantity'] as num?)?.toInt(),
      status: _statuses[m['status']] ?? OfferStatus.available,
      purchasable: m['purchasable'] as bool? ?? true,
      photoUrls: [
        if (media is List<dynamic>)
          for (final x in media)
            if (x is Map<String, dynamic> && _str(x['url']) != null)
              _url(_str(x['url'])!),
      ],
      createdAt:
          DateTime.tryParse(_str(m['createdAt']) ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  /// Le serveur peut renvoyer un chemin relatif (/media/...).
  String _url(String s) {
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
