import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/video_edit.dart';
import 'package:playshop_app/features/feed/presentation/widgets/studio/studio_trim_bar.dart';

/// Une seule découpe, comme WhatsApp : ce qui est entre les chevrons
/// est ce qui sera publié.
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
    const style = TextStyle(
      fontWeight: FontWeight.w700,
      color: Colors.white70,
      fontSize: 12,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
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
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_t(_s(clip.start)), style: style),
            Text(
              _t(_s(clip.length)),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: tooLong ? PsBrand.error : Colors.white,
              ),
            ),
            Text(_t(_s(clip.end)), style: style),
          ],
        ),
      ],
    );
  }
}
