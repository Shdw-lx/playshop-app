import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_frame.dart';
import 'package:video_player/video_player.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Vidéo en boucle, jouée seulement quand sa page est à l'écran.
/// Toucher = pause (⏸ affiché) / lecture (▶ qui s'efface). Sur le web elle
/// démarre sans le son (les navigateurs l'imposent).
class ImmersiveVideo extends StatefulWidget {
  const ImmersiveVideo({
    super.key,
    required this.postId,
    required this.url,
    required this.poster,
    required this.active,
  });

  final String postId;
  final String url;
  final String? poster;
  final bool active;

  @override
  State<ImmersiveVideo> createState() => _ImmersiveVideoState();
}

class _ImmersiveVideoState extends State<ImmersiveVideo> {
  VideoPlayerController? _c;
  bool _failed = false;
  bool _muted = kIsWeb;
  bool _pausedByUser = false;
  IconData? _icon;
  bool _iconVisible = false;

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
      await c.setVolume(_muted ? 0 : 1);
      if (!mounted) return;
      setState(() {});
      _sync();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _sync() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return;
    if (widget.active) {
      if (!_pausedByUser) c.play();
    } else {
      c.pause();
      c.seekTo(Duration.zero);
      _pausedByUser = false;
      _iconVisible = false;
    }
  }

  @override
  void didUpdateWidget(ImmersiveVideo old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) {
      _sync();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  void _toggle() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      c.pause();
      setState(() {
        _pausedByUser = true;
        _icon = Icons.pause_rounded;
        _iconVisible = true; // reste affiché tant que la vidéo est en pause
      });
    } else {
      c.play();
      setState(() {
        _pausedByUser = false;
        _icon = Icons.play_arrow_rounded;
        _iconVisible = true;
      });
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted && !_pausedByUser) setState(() => _iconVisible = false);
      });
    }
  }

  void _toggleSound() {
    setState(() => _muted = !_muted);
    _c?.setVolume(_muted ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = _c;
    final ready = c != null && c.value.isInitialized && !_failed;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (!ready) ImmersiveMedia(id: widget.postId, url: widget.poster),
        if (ready)
          PsGlowBackground(
            child: Center(
              child: AspectRatio(
                aspectRatio: c.value.aspectRatio,
                child: VideoPlayer(c),
              ),
            ),
          ),
        if (ready)
          GestureDetector(behavior: HitTestBehavior.opaque, onTap: _toggle),
        if (ready)
          IgnorePointer(
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _iconVisible ? 1 : 0,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_icon, color: Colors.white, size: 46),
                ),
              ),
            ),
          ),
        if (ready)
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              // Ajuste `top` pour la placer sous les trois points.
              child: Padding(
                padding: const EdgeInsets.only(top: 64, right: 12),
                child: Material(
                  color: Colors.black45,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: _muted ? l10n.videoSoundOn : l10n.videoSoundOff,
                    onPressed: _toggleSound,
                    icon: Icon(
                      _muted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
