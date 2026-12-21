import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Aperçu muet de quelques secondes dans une carte, puis retour à l'image.
/// Deux aperçus au maximum en même temps (données et mémoire).
class FeedVideoPreview extends StatefulWidget {
  const FeedVideoPreview({
    super.key,
    required this.id,
    required this.url,
    required this.cover,
  });

  final String id;
  final String url;

  /// L'image affichée avant et après l'aperçu.
  final Widget cover;

  @override
  State<FeedVideoPreview> createState() => _FeedVideoPreviewState();
}

class _FeedVideoPreviewState extends State<FeedVideoPreview> {
  static int _running = 0;
  static const _maxRunning = 2;
  static const _length = Duration(seconds: 3);

  VideoPlayerController? _c;
  Timer? _timer;
  bool _visible = false;
  bool _showing = false;

  Future<void> _start() async {
    if (_c != null || _running >= _maxRunning) return;
    _running++;
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _c = c;
    try {
      await c.initialize();
      await c.setVolume(0);
      if (!mounted || !_visible || _c != c) return _stop();
      await c.play();
      if (!mounted || _c != c) return;
      setState(() => _showing = true);
      _timer = Timer(_length, _stop);
    } catch (_) {
      _stop();
    }
  }

  void _stop({bool notify = true}) {
    _timer?.cancel();
    final c = _c;
    if (c == null) return;
    _c = null;
    _running--;
    c.dispose();
    if (notify && mounted) setState(() => _showing = false);
  }

  @override
  void dispose() {
    _stop(notify: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    final ready = c != null && c.value.isInitialized;
    return VisibilityDetector(
      key: Key('preview-${widget.id}'),
      onVisibilityChanged: (info) {
        _visible = info.visibleFraction >= .6;
        _visible ? _start() : _stop();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.cover,
          if (ready)
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _showing ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: c.value.size.width,
                    height: c.value.size.height,
                    child: VideoPlayer(c),
                  ),
                ),
              ),
            ),
          if (ready && _showing)
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: IgnorePointer(
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: c,
                  builder: (_, v, _) {
                    final total = v.duration.inMilliseconds;
                    final f = total == 0
                        ? 0.0
                        : (v.position.inMilliseconds / total).clamp(0.0, 1.0);
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: f,
                        minHeight: 3,
                        backgroundColor: PsColors.white25,
                        color: PsColors.textPrimary,
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
