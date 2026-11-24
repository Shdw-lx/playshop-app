import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/utils/count_format.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/shared/widgets/ps_cut_corner_clipper.dart';

/// Vignette d'une publication dans la grille du profil.
/// Sans [post], affiche un emplacement de chargement.
class ProfilePostTile extends StatelessWidget {
  const ProfilePostTile({
    super.key,
    required this.index,
    required this.onTap,
    this.post,
  });

  final int index;
  final Post? post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final gradients = PsBrand.mediaGradients;
    final item = post;

    return ClipPath(
      clipper: const PsCutCornerClipper(),
      child: InkWell(
        onTap: onTap,
        child: PsMediaFrame(
          gradient: gradients[index % gradients.length],
          imageUrl: item?.imageUrls.firstOrNull ?? item?.product?.thumbnailUrl,
          radius: 0,
          child: item == null
              ? null
              : Stack(
                  children: [
                    if (item.imageUrls.isEmpty && item.text.isNotEmpty)
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 20, 10, 28),
                          child: Center(
                            child: Text(
                              item.text,
                              textAlign: TextAlign.center,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.center,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: .55),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.favorite_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            formatCount(item.likeCount, locale: locale),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
