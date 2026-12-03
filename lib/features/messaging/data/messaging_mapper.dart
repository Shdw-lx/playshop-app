import 'package:playshop_app/features/messaging/domain/messaging.dart';

DateTime _date(Object? v) =>
    DateTime.tryParse('${v ?? ''}')?.toLocal() ??
    DateTime.fromMillisecondsSinceEpoch(0);

Peer peerFrom(Map<String, dynamic> m) {
  final name = (m['name'] as String?)?.trim();
  return Peer(
    id: '${m['userId']}',
    kind: PeerKind.user,
    name: name != null && name.isNotEmpty ? name : '${m['username'] ?? ''}',
    avatarUrl: m['avatarUrl'] as String?,
    username: (m['username'] as String?)?.replaceFirst('@', ''),
  );
}

MessageStatus statusFrom(Object? s) => switch (s) {
  'READ' => MessageStatus.read,
  'RECEIVED' => MessageStatus.delivered,
  _ => MessageStatus.sent,
};

/// Le serveur n'envoie pas « c'est moi » : dans une discussion à deux,
/// un message est le mien s'il ne vient pas de l'autre personne.
ChatMessage messageFrom(Map<String, dynamic> m, String peerId) => ChatMessage(
  id: '${m['id']}',
  clientId: '${m['clientMessageId'] ?? m['id']}',
  text: m['text'] as String? ?? '',
  sentAt: _date(m['createdAt']),
  mine: '${m['senderId']}' != peerId,
  status: statusFrom(m['status']),
);

Conversation conversationFrom(Map<String, dynamic> m) {
  final last = m['lastMessage'];
  return Conversation(
    id: '${m['id']}',
    peer: peerFrom((m['peer'] as Map<String, dynamic>?) ?? const {}),
    updatedAt: _date(
      m['lastMessageAt'] ?? (last is Map ? last['createdAt'] : null),
    ),
    lastText: last is Map ? (last['text'] as String? ?? '') : '',
    unreadCount: (m['unreadCount'] as num?)?.toInt() ?? 0,
  );
}
