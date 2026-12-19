import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/feed_rows.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/widgets/blurred_cover.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_tile_badges.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_video_preview.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/media_ratio.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Le média d'une carte de la grille : photo, vidéo (aperçu), ou texte sur
/// fond flou quand il est lié à une offre. Badges « ▶ durée » et « Nouveau ».
class FeedTileMedia extends StatelessWidget {
  const FeedTileMedia({super.key, required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final gradients = PsBrand.mediaGradients;
    final gradient = gradients[post.id.hashCode.abs() % gradients.length];
    final isVideo = post.videoUrl != null;
    final textOffer = isTextWithOffer(post);
    final cover = textOffer ? null : post.imageUrls.firstOrNull;

    final base = textOffer
        ? BlurredCover(url: post.product?.thumbnailUrl, decodeWidth: 40)
        : PsMediaFrame(gradient: gradient, imageUrl: cover, radius: 0);

    Widget content() => ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          isVideo
              ? FeedVideoPreview(id: post.id, url: post.videoUrl!, cover: base)
              : base,
          if (isVideo)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 56,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x73000000)],
                    ),
                  ),
                ),
              ),
            ),
          if (!isVideo && cover == null && post.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Center(
                child: Text(
                  post.text,
                  textAlign: TextAlign.center,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: PsText.section.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          if (!isVideo && post.imageUrls.length > 1 && !textOffer)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x8C0B0B0F),
                ),
                child: const Icon(
                  Icons.collections_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isVideo)
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: VideoDurationBadge(post.videoDuration),
                    ),
                  ),
                if (isNewPost(post))
                  const Flexible(
                    child: FittedBox(fit: BoxFit.scaleDown, child: NewBadge()),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    // Vidéo : carte haute, comme la maquette V1.
    if (isVideo) return AspectRatio(aspectRatio: 9 / 14, child: content());
    return MediaRatio(
      url: cover,
      builder: (_, ratio) => AspectRatio(aspectRatio: ratio, child: content()),
    );
  }
}
