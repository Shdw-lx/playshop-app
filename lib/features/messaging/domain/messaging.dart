import 'dart:typed_data';

import 'package:playshop_app/shared/utils/format_price.dart';

/// Avec qui on discute : une personne ou une boutique.
enum PeerKind { user, shop }

class Peer {
  const Peer({
    required this.id,
    required this.kind,
    required this.name,
    this.avatarUrl,
    this.username,
    this.shopId,
  });

  /// Identifiant de la personne (sert à reconnaître mes messages).
  final String id;
  final PeerKind kind;
  final String name;
  final String? avatarUrl;
  final String? username;

  /// Pour une discussion avec une boutique : l'identifiant de la boutique.
  final String? shopId;
}

/// L'offre à laquelle la conversation est rattachée (carte du haut).
class MessageOffer {
  const MessageOffer({
    required this.id,
    required this.name,
    required this.price,
    required this.currencyCode,
    this.thumbnailUrl,
  });

  final String id;
  final String name;
  final int price;
  final String currencyCode;
  final String? thumbnailUrl;

  String priceLabel(String locale) =>
      formatPrice(price, currencyCode: currencyCode, locale: locale);
}

class Conversation {
  const Conversation({
    required this.id,
    required this.peer,
    required this.updatedAt,
    this.lastText = '',
    this.lastHasMedia = false,
    this.unreadCount = 0,
    this.offer,
  });

  final String id;
  final Peer peer;
  final DateTime updatedAt;
  final String lastText;

  /// Le dernier message contient des photos (texte éventuellement vide).
  final bool lastHasMedia;
  final int unreadCount;
  final MessageOffer? offer;

  Conversation copyWith({
    String? lastText,
    bool? lastHasMedia,
    DateTime? updatedAt,
    int? unreadCount,
  }) => Conversation(
    id: id,
    peer: peer,
    offer: offer,
    updatedAt: updatedAt ?? this.updatedAt,
    lastText: lastText ?? this.lastText,
    lastHasMedia: lastHasMedia ?? this.lastHasMedia,
    unreadCount: unreadCount ?? this.unreadCount,
  );
}

/// Accusés : envoyé, reçu (délivré), lu. `failed` : à renvoyer.
enum MessageStatus { sending, sent, delivered, read, failed }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.clientId,
    required this.text,
    required this.sentAt,
    required this.mine,
    required this.status,
    this.offer,
    this.imageUrls = const [],
    this.localImages = const [],
  });

  final String id;

  /// Identifiant créé par l'app : évite les doublons à l'envoi.
  final String clientId;
  final String text;
  final DateTime sentAt;
  final bool mine;
  final MessageStatus status;

  /// Le produit joint au message (carte dans la bulle).
  final MessageOffer? offer;

  /// Photos déjà sur le serveur (adresses brutes, peut-être relatives).
  final List<String> imageUrls;

  /// Photos de l'appareil, affichées tant que le message vient d'être envoyé.
  final List<Uint8List> localImages;

  bool get hasImages => imageUrls.isNotEmpty || localImages.isNotEmpty;

  ChatMessage copyWith({
    MessageStatus? status,
    MessageOffer? offer,
    List<Uint8List>? localImages,
  }) => ChatMessage(
    id: id,
    clientId: clientId,
    text: text,
    sentAt: sentAt,
    mine: mine,
    status: status ?? this.status,
    offer: offer ?? this.offer,
    imageUrls: imageUrls,
    localImages: localImages ?? this.localImages,
  );
}

/// Évènements du temps réel.
sealed class MessagingEvent {
  const MessagingEvent();
}

final class MessageReceived extends MessagingEvent {
  const MessageReceived(this.conversationId, this.message);
  final String conversationId;
  final ChatMessage message;
}

final class MessageStatusChanged extends MessagingEvent {
  const MessageStatusChanged(this.conversationId, this.messageId, this.status);
  final String conversationId;
  final String messageId;
  final MessageStatus status;
}

final class UnreadChanged extends MessagingEvent {
  const UnreadChanged(this.total);
  final int total;
}
