import 'dart:async';
import 'dart:convert';

import 'package:stomp_dart_client/stomp_dart_client.dart';

/// Un message reçu sur l'un des canaux /user/queue/*.
class SocketFrame {
  const SocketFrame(this.queue, this.body);
  final String queue;
  final Map<String, dynamic> body;
}

/// Connexion STOMP au serveur (ws://…/ws), avec le même jeton que l'API.
/// Elle se reconnecte seule, avec un jeton à jour.
class MessagingSocket {
  MessagingSocket({required this.url, required this.token});

  final String url;
  final Future<String?> Function() token;

  static const _queues = ['messages', 'message-status', 'unread'];
  static const _retryAfter = Duration(seconds: 4);

  final _frames = StreamController<SocketFrame>.broadcast();
  StompClient? _client;
  Timer? _retry;
  bool _wanted = false;
  bool _starting = false;

  bool connected = false;
  Stream<SocketFrame> get frames => _frames.stream;

  Future<void> start() async {
    _wanted = true;
    if (_client != null || _starting) return;
    _starting = true;
    try {
      final t = await token();
      if (!_wanted) return;
      if (t == null || t.isEmpty) {
        _later();
        return;
      }
      late final StompClient client;
      client = StompClient(
        config: StompConfig(
          url: url,
          reconnectDelay: Duration.zero, // on gère nous-mêmes (jeton frais)
          stompConnectHeaders: {'Authorization': 'Bearer $t'},
          onConnect: (_) {
            connected = true;
            for (final q in _queues) {
              client.subscribe(
                destination: '/user/queue/$q',
                callback: (f) => _push(q, f.body),
              );
            }
            // Abonné : le serveur nous marque « en ligne » et livre les « reçu ».
            client.send(destination: '/app/chat.sync');
          },
          onStompError: (_) => _lost(),
          onWebSocketError: (_) => _lost(),
          onWebSocketDone: _lost,
        ),
      );
      _client = client;
      client.activate();
    } finally {
      _starting = false;
    }
  }

  void _push(String queue, String? body) {
    if (body == null || body.isEmpty) return;
    try {
      final d = jsonDecode(body);
      if (d is Map<String, dynamic>) _frames.add(SocketFrame(queue, d));
    } catch (_) {
      // Message illisible : ignoré.
    }
  }

  void _lost() {
    connected = false;
    _client?.deactivate();
    _client = null;
    if (_wanted) _later();
  }

  void _later() {
    _retry?.cancel();
    _retry = Timer(_retryAfter, start);
  }

  void stop() {
    _wanted = false;
    _retry?.cancel();
    _client?.deactivate();
    _client = null;
    connected = false;
  }
}
