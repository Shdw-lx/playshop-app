import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:video_player/video_player.dart';

String _mmss(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// Barre de progression de la vidéo (maquette I1) : se touche et se fait
/// glisser pour avancer ou reculer.
class VideoProgressBar extends StatefulWidget {
  const VideoProgressBar({
    super.key,
    required this.controller,
    required this.onScrubStart,
    required this.onScrub,
    required this.onScrubEnd,
  });

  final VideoPlayerController controller;
  final VoidCallback onScrubStart;
  final ValueChanged<Duration> onScrub;
  final ValueChanged<Duration> onScrubEnd;

  @override
  State<VideoProgressBar> createState() => _VideoProgressBarState();
}

class _VideoProgressBarState extends State<VideoProgressBar> {
  double? _drag; // 0..1 pendant le geste, sinon null

  Duration _at(double f) => Duration(
    milliseconds: (widget.controller.value.duration.inMilliseconds * f).round(),
  );

  double _frac(Offset p, double w) => (p.dx / w).clamp(0.0, 1.0);

  void _start(Offset p, double w) {
    widget.onScrubStart();
    final f = _frac(p, w);
    setState(() => _drag = f);
    widget.onScrub(_at(f));
  }

  void _move(Offset p, double w) {
    final f = _frac(p, w);
    setState(() => _drag = f);
    widget.onScrub(_at(f));
  }

  void _end() {
    final f = _drag;
    if (f != null) widget.onScrubEnd(_at(f));
    setState(() => _drag = null);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (d) => _start(d.localPosition, w),
          onHorizontalDragUpdate: (d) => _move(d.localPosition, w),
          onHorizontalDragEnd: (_) => _end(),
          onHorizontalDragCancel: _end,
          onTapDown: (d) => _start(d.localPosition, w),
          onTapUp: (_) => _end(),
          onTapCancel: _end,
          child: ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: widget.controller,
            builder: (context, v, _) {
              final total = v.duration.inMilliseconds;
              final live = total == 0
                  ? 0.0
                  : (v.position.inMilliseconds / total).clamp(0.0, 1.0);
              final f = _drag ?? live;
              final active = _drag != null;
              final h = active ? 6.0 : 3.0;
              return SizedBox(
                height: 28,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      height: h,
                      decoration: BoxDecoration(
                        color: PsColors.white20,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: f),
                      duration: active
                          ? Duration.zero
                          : const Duration(milliseconds: 500),
                      builder: (context, x, _) => FractionallySizedBox(
                        widthFactor: x,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          height: h,
                          decoration: BoxDecoration(
                            color: PsColors.textPrimary,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                    if (active)
                      Positioned(
                        left: f * w - 7,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    if (active)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 24,
                        child: Center(
                          child: Text(
                            '${_mmss(_at(f))} / ${_mmss(v.duration)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
