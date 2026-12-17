import 'package:flutter/material.dart';
import 'package:playshop_app/features/feed/domain/video_edit.dart';
import 'package:playshop_app/features/feed/presentation/widgets/studio/studio_trim_bar.dart';

/// Une seule découpe : ce qui est entre les poignées est ce qui sera publié.
/// Carte de verre sous la vidéo (maquette S3).
class StudioTimeline extends StatelessWidget {
  const StudioTimeline({
    super.key,
    required this.edit,
    required this.total,
    required this.onTrim,
  });

  final VideoEdit edit;
  final Duration total;
  final ValueChanged<RangeValues> onTrim;

  double _s(Duration d) => d.inMilliseconds / 1000;
  String _t(double s) => '${s.toStringAsFixed(1)} s';

  @override
  Widget build(BuildContext context) {
    final clip = edit.clips.first;
    final tooLong = edit.output > maxPostVideo;
    const muted = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: Color(0xFF9CA3AF),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      decoration: BoxDecoration(
        color: const Color(0x8C1A1A22),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0x1AFFFFFF)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          StudioTrimBar(
            total: _s(total),
            start: _s(clip.start),
            end: _s(clip.end),
            min: 0,
            max: _s(total),
            maxLength: (maxPostVideo.inMilliseconds / 1000 * edit.speed)
                .clamp(.5, double.infinity)
                .toDouble(),
            others: const [],
            onChanged: (s, e) => onTrim(RangeValues(s, e)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_t(_s(clip.start)), style: muted),
                Text(
                  _t(_s(clip.length)),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: tooLong
                        ? const Color(0xFFF43F5E)
                        : const Color(0xFFF8FAFC),
                  ),
                ),
                Text(_t(_s(clip.end)), style: muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
