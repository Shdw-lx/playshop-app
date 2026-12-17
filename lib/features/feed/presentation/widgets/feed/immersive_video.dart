import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_frame.dart';
import 'package:video_player/video_player.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_video_layers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_video_progress.dart';

/// Vidéo en boucle, jouée seulement quand sa page est à l'écran, avec le son
/// qu'on lui a posé dessus. Toucher = pause (⏸ affiché) / lecture (▶ qui
/// s'efface). Sur le web elle démarre sans le son (imposé par les navigateurs).
class ImmersiveVideo extends StatefulWidget {
  const ImmersiveVideo({
    super.key,
    required this.postId,
    required this.url,
    required this.poster,
    required this.active,
    this.sound,
  });

  final String postId;
  final String url;
  final String? poster;
  final bool active;
  final PostSound? sound;

  @override
  State<ImmersiveVideo> createState() => _ImmersiveVideoState();
}

class _ImmersiveVideoState extends State<ImmersiveVideo> {
  VideoPlayerController? _c; // la vidéo
  VideoPlayerController? _a; // le son posé dessus (facultatif)
  bool _failed = false;
  bool _muted = kIsWeb;
  bool _pausedByUser = false;
  IconData? _icon;
  bool _iconVisible = false;

  Iterable<VideoPlayerController> get _all => [?_c, ?_a];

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
      await _startSound();
      await _applyVolume();
      if (!mounted) return;
      setState(() {});
      _sync();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _startSound() async {
    final s = widget.sound;
    if (s == null) return;
    final a = VideoPlayerController.networkUrl(Uri.parse(s.url));
    try {
      await a.initialize();
      await a.setLooping(true);
      _a = a;
    } catch (_) {
      await a.dispose(); // sans le son, la vidéo garde son audio
    }
  }

  Future<void> _applyVolume() async {
    final v = _muted ? 0.0 : 1.0;
    await _c?.setVolume(_a == null ? v : 0);
    await _a?.setVolume(v);
  }

  void _sync() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return;
    if (widget.active) {
      if (!_pausedByUser) {
        for (final p in _all) {
          p.play();
        }
      }
    } else {
      for (final p in _all) {
        p.pause();
        p.seekTo(Duration.zero);
      }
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
    for (final p in _all) {
      p.dispose();
    }
    super.dispose();
  }

  void _toggle() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      for (final p in _all) {
        p.pause();
      }
      setState(() {
        _pausedByUser = true;
        _icon = Icons.pause_rounded;
        _iconVisible = true; // reste affiché tant que la vidéo est en pause
      });
    } else {
      for (final p in _all) {
        p.play();
      }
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

  bool _scrubResume = false;
  DateTime _lastSeek = DateTime(0);

  void _scrubStart() {
    _scrubResume = _c?.value.isPlaying ?? false;
    for (final p in _all) {
      p.pause();
    }
  }

  void _seekAll(Duration d) {
    _c?.seekTo(d);
    final a = _a;
    if (a != null) {
      final len = a.value.duration.inMilliseconds;
      if (len > 0) a.seekTo(Duration(milliseconds: d.inMilliseconds % len));
    }
  }

  void _scrub(Duration d) {
    final now = DateTime.now();
    if (now.difference(_lastSeek) < const Duration(milliseconds: 120)) return;
    _lastSeek = now;
    _seekAll(d);
  }

  void _scrubEnd(Duration d) {
    _seekAll(d);
    if (_scrubResume) {
      for (final p in _all) {
        p.play();
      }
    }
  }

  void _toggleSound() {
    setState(() => _muted = !_muted);
    _applyVolume();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = _c;
    final ready = c != null && c.value.isInitialized && !_failed;
    final safe = MediaQuery.viewPaddingOf(context).top;
    // Sous les onglets (maquette I1 : pastille à 108 px du haut).
    final top = (safe < 44.0 ? 44.0 : safe) + 8 + 44 + 14;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (!ready) ImmersiveMedia(id: widget.postId, url: widget.poster),
        if (ready) VideoStage(controller: c, poster: widget.poster),
        // Au-dessus de la vidéo (sur le web, elle capte sinon les clics).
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
          Positioned(
            left: 16,
            right: 16,
            top: top,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                VideoDurationPill(duration: c.value.duration),
                VideoSoundButton(
                  muted: _muted,
                  label: _muted ? l10n.videoSoundOn : l10n.videoSoundOff,
                  onTap: _toggleSound,
                ),
              ],
            ),
          ),
        if (ready)
          Positioned(
            left: 16,
            right: 16,
            bottom:
                (MediaQuery.viewPaddingOf(context).bottom < 24.0
                    ? 24.0
                    : MediaQuery.viewPaddingOf(context).bottom) +
                12,
            child: VideoProgressBar(
              controller: c,
              onScrubStart: _scrubStart,
              onScrub: _scrub,
              onScrubEnd: _scrubEnd,
            ),
          ),
      ],
    );
  }
}
