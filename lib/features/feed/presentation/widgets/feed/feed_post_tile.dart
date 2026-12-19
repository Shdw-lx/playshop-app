import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_tile_media.dart';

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
                FeedTileMedia(post: post),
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
