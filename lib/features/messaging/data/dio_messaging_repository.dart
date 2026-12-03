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

  Future<Map<String, dynamic>> _raw({String? cursor}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      _base,
      queryParameters: {'size': 30, 'cursor': ?cursor},
    );
    return res.data ?? const {};
  }

  Future<CursorPage<Conversation>> _page({String? cursor}) async {
    final data = await _raw(cursor: cursor);
    final items = [
      for (final m in (data['items'] as List?) ?? const [])
        if (m is Map<String, dynamic>) conversationFrom(m),
    ];
    for (final c in items) {
      _cache[c.id] = c;
    }
    return CursorPage(items, data['nextCursor'] as String?);
  }

  bool _matches(Conversation c, String q) =>
      c.peer.name.toLowerCase().contains(q) ||
      c.lastText.toLowerCase().contains(q);

  @override
  Future<CursorPage<Conversation>> conversations({
    String? query,
    String? cursor,
  }) async {
    final q = query?.trim().toLowerCase();
    if (q == null || q.isEmpty) return _page(cursor: cursor);
    // Le serveur n'a pas de recherche : on filtre les pages chargées.
    final found = <Conversation>[];
    var next = cursor;
    for (var i = 0; i < 5; i++) {
      final page = await _page(cursor: next);
      found.addAll(page.items.where((c) => _matches(c, q)));
      next = page.nextCursor;
      if (next == null || found.length >= 10) break;
    }
    return CursorPage(found, next);
  }

  @override
  Future<Conversation> conversation(String id) async {
    final hit = _cache[id];
    if (hit != null) return hit;
    String? next;
    for (var i = 0; i < 10; i++) {
      final page = await _page(cursor: next);
      final found = page.items.where((c) => c.id == id).firstOrNull;
      if (found != null) return found;
      next = page.nextCursor;
      if (next == null) break;
    }
    throw StateError('Conversation introuvable');
  }

  @override
  Future<Conversation> open({
    required PeerKind kind,
    required String id,
    String? offerId,
  }) async {
    // L'API n'ouvre une discussion qu'avec une PERSONNE (userId). Pour une
    // boutique il faut que le serveur accepte un shopId : en attendant,
    // « bientôt ».
    if (kind == PeerKind.shop) throw const MessagingUnavailable();
    final res = await _dio.post<Map<String, dynamic>>(
      _base,
      data: {'userId': id},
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
  }) async {
    final peerId = (await conversation(conversationId)).peer.id;
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$conversationId/messages',
      data: {
        'conversationId': conversationId,
        'clientMessageId': clientId,
        'text': text,
      },
    );
    return messageFrom(res.data ?? const {}, peerId);
  }

  @override
  Future<void> markRead(String conversationId) async {
    await _dio.put<void>('$_base/$conversationId/read');
  }

  @override
  Future<int> unreadCount() async {
    final res = await _dio.get<Map<String, dynamic>>('$_base/unread-count');
    return (res.data?['total'] as num?)?.toInt() ?? 0;
  }

  @override
  Stream<MessagingEvent> events() => _realtime.events;
}
