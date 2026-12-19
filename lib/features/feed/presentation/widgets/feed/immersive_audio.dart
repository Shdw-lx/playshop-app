import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Joue le son d'une publication photo ou carrousel, en boucle, tant que sa
/// page est à l'écran. Rien à afficher. Sur le web, le navigateur peut
/// refuser de démarrer un son sans geste : on reste alors silencieux.
class ImmersiveAudio extends StatefulWidget {
  const ImmersiveAudio({super.key, required this.url, required this.active});

  final String url;
  final bool active;

  @override
  State<ImmersiveAudio> createState() => _ImmersiveAudioState();
}

class _ImmersiveAudioState extends State<ImmersiveAudio> {
  VideoPlayerController? _c;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _c = c;
    try {
      await c.initialize();
      await c.setLooping(true);
      _ready = true;
      if (mounted) _sync();
    } catch (_) {
      // Pas de son : la publication reste affichée normalement.
    }
  }

  Future<void> _sync() async {
    final c = _c;
    if (c == null || !_ready) return;
    try {
      if (widget.active) {
        await c.play();
      } else {
        await c.pause();
        await c.seekTo(Duration.zero);
      }
    } catch (_) {}
  }

  @override
  void didUpdateWidget(ImmersiveAudio old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sync();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
