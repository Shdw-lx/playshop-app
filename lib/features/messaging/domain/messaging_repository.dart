import 'package:playshop_app/features/messaging/domain/messaging.dart';

class CursorPage<T> {
  const CursorPage(this.items, this.nextCursor);
  final List<T> items;
  final String? nextCursor;
}

/// Levée tant que le serveur n'a pas la messagerie.
class MessagingUnavailable implements Exception {
  const MessagingUnavailable();
}

/// Contrat de la messagerie. L'implémentation réelle viendra avec le backend.
abstract class MessagingRepository {
  /// [query] : recherche faite par le serveur ; [unreadOnly] : non lus seulement.
  Future<CursorPage<Conversation>> conversations({
    String? query,
    bool unreadOnly = false,
    String? cursor,
  });
  Future<Conversation> conversation(String id);

  /// Ouvre (ou retrouve) la conversation avec une personne ou une boutique.
  Future<Conversation> open({
    required PeerKind kind,
    required String id,
    String? offerId,
  });

  /// Du plus récent au plus ancien.
  Future<CursorPage<ChatMessage>> messages(
    String conversationId, {
    String? cursor,
  });
  Future<ChatMessage> send(
    String conversationId, {
    required String text,
    required String clientId,
    String? offerId,
    List<String> attachmentIds = const [],
  });
  Future<void> markRead(String conversationId);
  Future<void> markUnread(String conversationId);
  Future<int> unreadCount();
  Stream<MessagingEvent> events();
}
