import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/shared/widgets/ps_price_tag.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_video_preview.dart';

/// Une publication dans la grille : image ou aperçu vidéo, auteur, ♥,
/// et l'étiquette de prix si elle est liée à une offre.
class FeedPostTile extends StatelessWidget {
  const FeedPostTile({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final gradients = PsBrand.mediaGradients;
    final gradient = gradients[post.id.hashCode.abs() % gradients.length];
    final cover = post.imageUrls.firstOrNull;
    final product = post.product;
    final isVideo = post.videoUrl != null;
    final count = post.imageUrls.length;

    return Semantics(
      button: true,
      label: '${post.authorName}. ${post.text}',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: .75,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              isVideo
                  ? FeedVideoPreview(
                      id: post.id,
                      url: post.videoUrl!,
                      cover: PsMediaFrame(
                        gradient: gradient,
                        imageUrl: cover,
                        radius: 0,
                      ),
                    )
                  : PsMediaFrame(
                      gradient: gradient,
                      imageUrl: cover,
                      radius: 0,
                    ),
              if (cover == null && post.text.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 44),
                  child: Center(
                    child: Text(
                      post.text,
                      textAlign: TextAlign.center,
                      maxLines: 6,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(0, .35),
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00080518), Color(0xD9080518)],
                    ),
                  ),
                ),
              ),
              if (!isVideo && count > 1)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x8C080518),
                    ),
                    child: const Icon(
                      Icons.collections_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              if (product != null)
                Positioned(
                  left: 10,
                  bottom: 40,
                  child: PsPriceTag(product.priceLabel(locale)),
                ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Row(
                  spacing: 6,
                  children: [
                    FeedAvatar(
                      name: post.authorName,
                      url: post.authorAvatarUrl,
                      size: 22,
                    ),
                    Expanded(
                      child: Text(
                        post.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.favorite_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                    Text(
                      '${post.likeCount}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(onTap: onTap),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
