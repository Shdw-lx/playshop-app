import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_video_preview.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/media_ratio.dart';

/// Une publication dans la grille : média, puis nom et prix si elle est liée
/// à une offre, auteur et ♥ (maquettes F1/F2).
class FeedPostTile extends StatelessWidget {
  const FeedPostTile({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final locale = Localizations.localeOf(context).languageCode;
    final product = post.product;
    final hasCover = post.imageUrls.isNotEmpty;

    return Semantics(
      button: true,
      label: '${post.authorName}. ${post.text}',
      excludeSemantics: true,
      child: Material(
        color: PsGlass.fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: PsGlass.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                _Media(post: post),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      if (product != null) ...[
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PsText.bodyStrong.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        Text(
                          product.priceLabel(locale),
                          style: PsText.price.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: p.warm,
                          ),
                        ),
                      ] else if (hasCover && post.text.isNotEmpty)
                        Text(
                          post.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: PsText.caption.copyWith(color: p.textPrimary),
                        ),
                      Row(
                        spacing: 6,
                        children: [
                          FeedAvatar(
                            name: post.authorName,
                            url: post.authorAvatarUrl,
                            size: 20,
                          ),
                          Expanded(
                            child: Text(
                              post.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PsText.caption.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.favorite_rounded,
                            size: 13,
                            color: post.likedByMe ? p.danger : p.textSecondary,
                          ),
                          Text(
                            '${post.likeCount}',
                            style: PsText.caption.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Media extends StatelessWidget {
  const _Media({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final gradients = PsBrand.mediaGradients;
    final gradient = gradients[post.id.hashCode.abs() % gradients.length];
    final cover = post.imageUrls.firstOrNull;
    final isVideo = post.videoUrl != null;

    final base = PsMediaFrame(gradient: gradient, imageUrl: cover, radius: 0);

    return MediaRatio(
      url: cover,
      builder: (_, ratio) => AspectRatio(
        aspectRatio: ratio,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              isVideo
                  ? FeedVideoPreview(
                      id: post.id,
                      url: post.videoUrl!,
                      cover: base,
                    )
                  : base,
              if (cover == null && post.text.isNotEmpty)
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
              if (!isVideo && post.imageUrls.length > 1)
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
            ],
          ),
        ),
      ),
    );
  }
}