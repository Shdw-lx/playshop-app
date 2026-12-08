import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/domain/messaging_repository.dart';

/// En attendant le backend : aucune donnée inventée, les écrans affichent
/// « bientôt disponible ». À remplacer par `DioMessagingRepository`.
class UnavailableMessagingRepository implements MessagingRepository {
  const UnavailableMessagingRepository();

  Never _no() => throw const MessagingUnavailable();

  @override
  Future<CursorPage<Conversation>> conversations({
    String? query,
    bool unreadOnly = false,
    String? cursor,
  }) async => _no();

  @override
  Future<Conversation> conversation(String id) async => _no();

  @override
  Future<Conversation> open({
    required PeerKind kind,
    required String id,
    String? offerId,
  }) async => _no();

  @override
  Future<CursorPage<ChatMessage>> messages(
    String conversationId, {
    String? cursor,
  }) async => _no();

  @override
  Future<ChatMessage> send(
    String conversationId, {
    required String text,
    required String clientId,
    String? offerId,
    List<String> attachmentIds = const [],
  }) async => _no();

  @override
  Future<void> markRead(String conversationId) async {}

  @override
  Future<void> markUnread(String conversationId) async {}

  @override
  Future<int> unreadCount() async => 0;

  @override
  Stream<MessagingEvent> events() => const Stream.empty();
}
