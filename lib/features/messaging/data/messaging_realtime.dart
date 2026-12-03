import 'dart:async';

import 'package:playshop_app/features/messaging/data/messaging_mapper.dart';
import 'package:playshop_app/features/messaging/data/messaging_socket.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';

class MessagingRealtime {
  MessagingRealtime({
    required this.socket,
    required this.peerOf,
    required this.firstPage,
  });

  final MessagingSocket socket;

  /// Identifiant de l'autre personne d'une conversation.
  final Future<String> Function(String conversationId) peerOf;

  /// Première page de conversations, brute (secours si le socket est coupé).
  final Future<Map<String, dynamic>> Function() firstPage;

  static const _pollEvery = Duration(seconds: 6);

  final _last = <String, ({String id, MessageStatus status})>{};
  late final _controller = StreamController<MessagingEvent>.broadcast(
    onListen: _start,
    onCancel: _stop,
  );
  StreamSubscription<SocketFrame>? _frames;
  Timer? _timer;
  bool _polling = false;
  bool _baselined = false;

  Stream<MessagingEvent> get events => _controller.stream;

  void _start() {
    _baselined = false;
    _frames = socket.frames.listen(_onFrame);
    unawaited(socket.start());
    unawaited(_poll());
    _timer = Timer.periodic(_pollEvery, (_) => _poll());
  }

  void _stop() {
    _timer?.cancel();
    _frames?.cancel();
    socket.stop();
    _last.clear();
  }

  Future<void> _onFrame(SocketFrame f) async {
    try {
      final convId = '${f.body['conversationId']}';
      switch (f.queue) {
        case 'messages':
          final msg = messageFrom(f.body, await peerOf(convId));
          _controller.add(MessageReceived(convId, msg));
        case 'message-status':
          final status = statusFrom(f.body['status']);
          for (final id in (f.body['messageIds'] as List?) ?? const []) {
            _controller.add(MessageStatusChanged(convId, '$id', status));
          }
        case 'unread':
          _controller.add(
            UnreadChanged((f.body['total'] as num?)?.toInt() ?? 0),
          );
      }
    } catch (_) {
      // Un message qu'on ne sait pas lire ne doit pas couper le flux.
    }
  }

  /// Secours : seulement tant que le socket n'est pas connecté.
  Future<void> _poll() async {
    if (_polling || !_controller.hasListener) return;
    if (socket.connected) {
      _baselined = false;
      return;
    }
    _polling = true;
    try {
      final data = await firstPage();
      for (final m in (data['items'] as List?) ?? const []) {
        if (m is! Map<String, dynamic>) continue;
        final last = m['lastMessage'];
        if (last is! Map<String, dynamic>) continue;
        final convId = '${m['id']}';
        final msg = messageFrom(last, '${(m['peer'] as Map?)?['userId']}');
        final prev = _last[convId];
        _last[convId] = (id: msg.id, status: msg.status);
        if (!_baselined) continue;
        if (prev == null || prev.id != msg.id) {
          _controller.add(MessageReceived(convId, msg));
        } else if (prev.status != msg.status) {
          _controller.add(MessageStatusChanged(convId, msg.id, msg.status));
        }
      }
      _baselined = true;
    } catch (_) {
      // Réseau coupé : on réessaie au prochain passage.
    } finally {
      _polling = false;
    }
  }
}
