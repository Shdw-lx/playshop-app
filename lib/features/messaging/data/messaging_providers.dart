import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/core/security/token_storage.dart';
import 'package:playshop_app/features/messaging/data/dio_messaging_repository.dart';
import 'package:playshop_app/features/messaging/data/messaging_socket.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/domain/messaging_repository.dart';
import 'package:playshop_app/features/messaging/data/conversation_filter.dart';

final messagingSocketProvider = Provider<MessagingSocket>((ref) {
  final base = Uri.parse(ref.watch(dioProvider).options.baseUrl);
  final url = Uri(
    scheme: base.scheme == 'https' ? 'wss' : 'ws',
    host: base.host,
    port: base.hasPort ? base.port : null,
    path: '/ws',
  ).toString();
  final socket = MessagingSocket(
    url: url,
    token: () => ref
        .read(tokenStorageProvider)
        .readAccessToken(), // ← à remplacer, voir ci-dessous
  );
  ref.onDispose(socket.stop);
  return socket;
});

final messagingRepositoryProvider = Provider<MessagingRepository>((ref) {
  // Un autre compte = un dépôt neuf (pas de conversations de l'ancien).
  ref.watch(sessionControllerProvider);
  return DioMessagingRepository(
    ref.watch(dioProvider),
    ref.watch(messagingSocketProvider),
  );
});

/// Texte tapé dans la recherche de conversations.
class ConversationQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final conversationQueryProvider = NotifierProvider<ConversationQuery, String>(
  ConversationQuery.new,
);

class ConversationsController extends AsyncNotifier<List<Conversation>> {
  MessagingRepository get _repo => ref.read(messagingRepositoryProvider);
  String? _cursor;
  bool _loadingMore = false;

  @override
  Future<List<Conversation>> build() async {
    ref.watch(sessionControllerProvider);
    final query = ref.watch(conversationQueryProvider).trim();
    final unread =
        ref.watch(conversationFilterProvider) == ConversationFilter.unread;
    final sub = _repo.events().listen(_onEvent);
    ref.onDispose(sub.cancel);
    final page = await _repo.conversations(
      query: query.isEmpty ? null : query,
      unreadOnly: unread,
    );
    _cursor = page.nextCursor;
    return page.items;
  }

  void _onEvent(MessagingEvent e) {
    if (e is! MessageReceived) return;
    final list = state.value;
    if (list == null) return;
    final i = list.indexWhere((c) => c.id == e.conversationId);
    if (i < 0) return ref.invalidateSelf(); // nouvelle conversation
    final c = list[i];
    final updated = c.copyWith(
      lastText: e.message.text,
      lastHasMedia: e.message.hasImages,
      updatedAt: e.message.sentAt,
      unreadCount: e.message.mine ? c.unreadCount : c.unreadCount + 1,
    );
    state = AsyncData([updated, ...list.where((x) => x.id != c.id)]);
  }

  void _setUnread(String id, int count) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([
      for (final c in list)
        if (c.id == id) c.copyWith(unreadCount: count) else c,
    ]);
  }

  /// Marque une conversation lue ou non lue. L'écran change tout de suite ;
  /// si le serveur refuse, on remet l'ancien état et on renvoie `false`.
  Future<bool> setRead(String id, {required bool read}) async {
    final prev = state.value?.where((c) => c.id == id).firstOrNull;
    if (prev == null) return false;
    _setUnread(id, read ? 0 : (prev.unreadCount > 0 ? prev.unreadCount : 1));
    try {
      if (read) {
        await _repo.markRead(id);
      } else {
        await _repo.markUnread(id);
      }
      ref.invalidate(unreadCountProvider);
      return true;
    } catch (_) {
      if (ref.mounted) _setUnread(id, prev.unreadCount);
      return false;
    }
  }

  Future<void> loadMore() async {
    final cursor = _cursor;
    if (cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final query = ref.read(conversationQueryProvider).trim();
      final page = await _repo.conversations(
        query: query.isEmpty ? null : query,
        unreadOnly:
            ref.read(conversationFilterProvider) == ConversationFilter.unread,
        cursor: cursor,
      );
      _cursor = page.nextCursor;
      final current = state.value ?? const <Conversation>[];
      final known = {for (final c in current) c.id};
      state = AsyncData([
        ...current,
        for (final c in page.items)
          if (!known.contains(c.id)) c,
      ]);
    } catch (_) {
      // On réessaiera au prochain défilement.
    } finally {
      _loadingMore = false;
    }
  }
}

final conversationsProvider =
    AsyncNotifierProvider<ConversationsController, List<Conversation>>(
      ConversationsController.new,
    );

/// Une conversation (en-tête de l'écran de discussion).
final conversationProvider = FutureProvider.autoDispose
    .family<Conversation, String>(
      (ref, id) => ref.watch(messagingRepositoryProvider).conversation(id),
    );

/// Nombre de messages non lus (pastille de la barre du bas).
class UnreadCountController extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    final session = ref.watch(sessionControllerProvider);
    if (session != SessionStatus.signedIn) return 0;
    final repo = ref.read(messagingRepositoryProvider);
    final sub = repo.events().listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);
    try {
      return await repo.unreadCount();
    } catch (_) {
      return 0;
    }
  }
}

final unreadCountProvider = AsyncNotifierProvider<UnreadCountController, int>(
  UnreadCountController.new,
);
