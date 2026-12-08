import 'package:playshop_app/features/messaging/domain/messaging.dart';

DateTime _date(Object? v) =>
    DateTime.tryParse('${v ?? ''}')?.toLocal() ??
    DateTime.fromMillisecondsSinceEpoch(0);

Peer peerFrom(Map<String, dynamic> m, [Map<String, dynamic>? shop]) {
  final isShop = m['kind'] == 'SHOP' || m['shopId'] != null;
  final name = (m['name'] as String?)?.trim();
  final shopName = (shop?['name'] as String?)?.trim();
  final shopRefId = shop?['id'] as String?;
  final shopLogo = shop?['logoUrl'] as String?;
  final shown = isShop && shopName != null && shopName.isNotEmpty
      ? shopName
      : (name != null && name.isNotEmpty ? name : '${m['username'] ?? ''}');
  return Peer(
    id: '${m['userId']}',
    kind: isShop ? PeerKind.shop : PeerKind.user,
    shopId: m['shopId'] as String? ?? (isShop ? shopRefId : null),
    name: shown,
    avatarUrl: (isShop ? shopLogo : null) ?? m['avatarUrl'] as String?,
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
MessageOffer? offerFrom(Object? raw) {
  if (raw is! Map<String, dynamic> || raw['id'] == null) return null;
  return MessageOffer(
    id: '${raw['id']}',
    name: raw['name'] as String? ?? '',
    price: (raw['price'] as num?)?.toInt() ?? 0,
    currencyCode: raw['currency'] as String? ?? 'XAF',
    thumbnailUrl: raw['thumbnailUrl'] as String?,
  );
}

/// Le serveur n'envoie pas « c'est moi » : dans une discussion à deux,
/// un message est le mien s'il ne vient pas de l'autre personne.
ChatMessage messageFrom(Map<String, dynamic> m, String peerId) => ChatMessage(
  id: '${m['id']}',
  clientId: '${m['clientMessageId'] ?? m['id']}',
  text: m['text'] as String? ?? '',
  sentAt: _date(m['createdAt']),
  mine: '${m['senderId']}' != peerId,
  status: statusFrom(m['status']),
  offer: offerFrom(m['product']),
  imageUrls: imageUrlsFrom(m['attachments']),
);

List<String> imageUrlsFrom(Object? raw) {
  final urls = <String>[];
  if (raw is! List) return urls;
  for (final a in raw) {
    if (a is! Map<String, dynamic>) continue;
    final kind = '${a['kind'] ?? 'IMAGE'}'.toUpperCase();
    final url = (a['url'] ?? a['thumbnailUrl']) as String?;
    if (kind.contains('IMAGE') && url != null && url.isNotEmpty) urls.add(url);
  }
  return urls;
}

Conversation conversationFrom(Map<String, dynamic> m) {
  final last = m['lastMessage'];
  return Conversation(
    id: '${m['id']}',
    peer: peerFrom(
      (m['peer'] as Map<String, dynamic>?) ?? const {},
      m['shop'] as Map<String, dynamic>?,
    ),
    updatedAt: _date(
      m['lastMessageAt'] ?? (last is Map ? last['createdAt'] : null),
    ),
    lastText: last is Map ? (last['text'] as String? ?? '') : '',
    lastHasMedia: last is Map && imageUrlsFrom(last['attachments']).isNotEmpty,
    unreadCount: (m['unreadCount'] as num?)?.toInt() ?? 0,
  );
}
