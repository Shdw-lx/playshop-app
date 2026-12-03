import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/core/security/token_storage.dart';
import 'package:playshop_app/features/messaging/data/dio_messaging_repository.dart';
import 'package:playshop_app/features/messaging/data/messaging_socket.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/domain/messaging_repository.dart';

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
    final sub = _repo.events().listen(_onEvent);
    ref.onDispose(sub.cancel);
    final page = await _repo.conversations(query: query.isEmpty ? null : query);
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
      updatedAt: e.message.sentAt,
      unreadCount: e.message.mine ? c.unreadCount : c.unreadCount + 1,
    );
    state = AsyncData([updated, ...list.where((x) => x.id != c.id)]);
  }

  Future<void> loadMore() async {
    final cursor = _cursor;
    if (cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final query = ref.read(conversationQueryProvider).trim();
      final page = await _repo.conversations(
        query: query.isEmpty ? null : query,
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
