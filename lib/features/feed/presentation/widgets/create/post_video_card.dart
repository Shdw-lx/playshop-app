import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_media_strip.dart';

/// Vidéo choisie (nom, durée) ou tuile pour en choisir une.
class PostVideoCard extends StatelessWidget {
  const PostVideoCard({
    super.key,
    required this.video,
    required this.onPick,
    required this.onRemove,
    required this.onEdit,
  });

  final PostVideo? video;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final VoidCallback onEdit;

  String _duration(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = video;
    if (v == null) {
      return PostPickTile(
        icon: Icons.videocam_outlined,
        title: l10n.createPostVideoPick,
        hint: l10n.createPostVideoMax,
        onTap: onPick,
      );
    }
    final d = v.edit?.output ?? v.duration;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: PsBrand.violet.withValues(alpha: .28),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (d != null)
                  Text(
                    _duration(d),
                    style: const TextStyle(
                      fontSize: 13,
                      color: PsBrand.fieldHint,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: Text(l10n.studioEdit)),
          IconButton(
            tooltip: l10n.createPostVideoRemove,
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, color: PsBrand.fieldHint),
          ),
        ],
      ),
    );
  }
}
