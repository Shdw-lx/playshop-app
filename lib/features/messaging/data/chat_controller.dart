import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/messaging/data/messaging_providers.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';

/// Messages d'une conversation, du plus récent au plus ancien.
final chatProvider = AsyncNotifierProvider.autoDispose
    .family<ChatController, List<ChatMessage>, String>(ChatController.new);

class ChatController extends AsyncNotifier<List<ChatMessage>> {
  ChatController(this.conversationId);

  final String conversationId;
  String? _cursor;
  bool _loadingMore = false;

  @override
  Future<List<ChatMessage>> build() async {
    final repo = ref.read(messagingRepositoryProvider);
    final sub = repo.events().listen(_onEvent);
    ref.onDispose(sub.cancel);
    final page = await repo.messages(conversationId);
    _cursor = page.nextCursor;
    unawaited(_markRead());
    return page.items;
  }

  Future<void> _markRead() async {
    try {
      await ref.read(messagingRepositoryProvider).markRead(conversationId);
      ref.invalidate(unreadCountProvider);
      ref.invalidate(conversationsProvider);
    } catch (_) {
      // Pas grave : ce sera refait à la prochaine ouverture.
    }
  }

  void _onEvent(MessagingEvent e) {
    final list = state.value;
    if (list == null) return;
    switch (e) {
      case MessageReceived(:final conversationId, :final message)
          when conversationId == this.conversationId:
        final i = list.indexWhere(
          (m) => m.id == message.id || m.clientId == message.clientId,
        );
        if (i >= 0) {
          state = AsyncData([...list]..[i] = message);
        } else {
          state = AsyncData([message, ...list]);
          if (!message.mine) unawaited(_markRead());
        }
      case MessageStatusChanged(
            :final conversationId,
            :final messageId,
            :final status,
          )
          when conversationId == this.conversationId:
        _replace(messageId, (m) => m.copyWith(status: status), byId: true);
      default:
    }
  }

  void _replace(
    String key,
    ChatMessage Function(ChatMessage) change, {
    bool byId = false,
  }) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([
      for (final m in list)
        if ((byId ? m.id : m.clientId) == key) change(m) else m,
    ]);
  }

  Future<void> send(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final clientId = _newClientId();
    final local = ChatMessage(
      id: clientId,
      clientId: clientId,
      text: clean,
      sentAt: DateTime.now(),
      mine: true,
      status: MessageStatus.sending,
    );
    state = AsyncData([local, ...state.value ?? const <ChatMessage>[]]);
    await _deliver(local);
  }

  Future<void> retry(String clientId) async {
    final m = state.value?.where((x) => x.clientId == clientId).firstOrNull;
    if (m == null || m.status != MessageStatus.failed) return;
    await _deliver(m);
  }

  Future<void> _deliver(ChatMessage m) async {
    _replace(m.clientId, (x) => x.copyWith(status: MessageStatus.sending));
    try {
      final sent = await ref
          .read(messagingRepositoryProvider)
          .send(conversationId, text: m.text, clientId: m.clientId);
      _replace(m.clientId, (_) => sent);
      ref.invalidate(conversationsProvider);
    } catch (_) {
      _replace(m.clientId, (x) => x.copyWith(status: MessageStatus.failed));
    }
  }

  Future<void> loadMore() async {
    final cursor = _cursor;
    if (cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final page = await ref
          .read(messagingRepositoryProvider)
          .messages(conversationId, cursor: cursor);
      _cursor = page.nextCursor;
      final current = state.value ?? const <ChatMessage>[];
      final known = {for (final m in current) m.id};
      state = AsyncData([
        ...current,
        for (final m in page.items)
          if (!known.contains(m.id)) m,
      ]);
    } catch (_) {
      // On réessaiera au prochain défilement.
    } finally {
      _loadingMore = false;
    }
  }
}

/// UUID v4 : le serveur s'en sert pour ne pas enregistrer deux fois un message.
String _newClientId() {
  final r = Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  String h(Iterable<int> i) =>
      i.map((x) => b[x].toRadixString(16).padLeft(2, '0')).join();
  return '${h([0, 1, 2, 3])}-${h([4, 5])}-${h([6, 7])}-${h([8, 9])}-${h([10, 11, 12, 13, 14, 15])}';
}
