import 'package:dio/dio.dart';
import 'package:playshop_app/features/messaging/data/messaging_mapper.dart';
import 'package:playshop_app/features/messaging/data/messaging_realtime.dart';
import 'package:playshop_app/features/messaging/data/messaging_socket.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/domain/messaging_repository.dart';

/// Messagerie réelle : REST /conversations + temps réel STOMP.
class DioMessagingRepository implements MessagingRepository {
  DioMessagingRepository(this._dio, MessagingSocket socket) {
    _realtime = MessagingRealtime(
      socket: socket,
      peerOf: (id) async => (await conversation(id)).peer.id,
      firstPage: _raw,
    );
  }

  final Dio _dio;
  late final MessagingRealtime _realtime;

  // Le client Dio ajoute déjà /v1 devant.
  static const _base = '/conversations';

  final _cache = <String, Conversation>{};

  Future<Map<String, dynamic>> _raw({
    String? cursor,
    String? query,
    bool unreadOnly = false,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      _base,
      queryParameters: {
        'size': 30,
        'cursor': ?cursor,
        if (query != null && query.isNotEmpty) 'q': query,
        if (unreadOnly) 'unread': true,
      },
    );
    return res.data ?? const {};
  }

  Future<CursorPage<Conversation>> _page({
    String? cursor,
    String? query,
    bool unreadOnly = false,
  }) async {
    final data = await _raw(
      cursor: cursor,
      query: query,
      unreadOnly: unreadOnly,
    );
    final items = [
      for (final m in (data['items'] as List?) ?? const [])
        if (m is Map<String, dynamic>) conversationFrom(m),
    ];
    for (final c in items) {
      _cache[c.id] = c;
    }
    return CursorPage(items, data['nextCursor'] as String?);
  }

  @override
  Future<CursorPage<Conversation>> conversations({
    String? query,
    bool unreadOnly = false,
    String? cursor,
  }) => _page(cursor: cursor, query: query?.trim(), unreadOnly: unreadOnly);

  @override
  Future<Conversation> conversation(String id) async {
    final hit = _cache[id];
    if (hit != null) return hit;
    final res = await _dio.get<Map<String, dynamic>>('$_base/$id');
    final c = conversationFrom(res.data ?? const {});
    _cache[c.id] = c;
    return c;
  }

  @override
  Future<Conversation> open({
    required PeerKind kind,
    required String id,
    String? offerId,
  }) async {
    // Une boutique s'ouvre par son shopId, une personne par son userId.
    // Le serveur ne rattache pas encore une offre à l'ouverture (offerId).
    final res = await _dio.post<Map<String, dynamic>>(
      _base,
      data: kind == PeerKind.shop ? {'shopId': id} : {'userId': id},
    );
    final c = conversationFrom(res.data ?? const {});
    _cache[c.id] = c;
    return c;
  }

  @override
  Future<CursorPage<ChatMessage>> messages(
    String conversationId, {
    String? cursor,
  }) async {
    final peerId = (await conversation(conversationId)).peer.id;
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/$conversationId/messages',
      queryParameters: {'size': 30, 'cursor': ?cursor},
    );
    final data = res.data ?? const {};
    final items = [
      for (final m in (data['items'] as List?) ?? const [])
        if (m is Map<String, dynamic>) messageFrom(m, peerId),
    ]..sort((a, b) => b.sentAt.compareTo(a.sentAt));
    return CursorPage(items, data['nextCursor'] as String?);
  }

  @override
  Future<ChatMessage> send(
    String conversationId, {
    required String text,
    required String clientId,
    String? offerId,
    List<String> attachmentIds = const [],
  }) async {
    final peerId = (await conversation(conversationId)).peer.id;
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$conversationId/messages',
      data: {
        'conversationId': conversationId,
        'clientMessageId': clientId,
        'text': text,
        'productId': ?offerId,
        if (attachmentIds.isNotEmpty) 'attachmentIds': attachmentIds,
      },
    );
    return messageFrom(res.data ?? const {}, peerId);
  }

  @override
  Future<void> markRead(String conversationId) async {
    await _dio.put<void>('$_base/$conversationId/read');
  }

  @override
  Future<void> markUnread(String conversationId) async {
    await _dio.put<void>('$_base/$conversationId/unread');
  }

  @override
  Future<int> unreadCount() async {
    final res = await _dio.get<Map<String, dynamic>>('$_base/unread-count');
    return (res.data?['total'] as num?)?.toInt() ?? 0;
  }

  @override
  Stream<MessagingEvent> events() => _realtime.events;
}
