import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/utils/count_format.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Vignette à un seul coin coupé (haut droit), façon étiquette.
class _CutCornerClipper extends CustomClipper<Path> {
  const _CutCornerClipper();

  static const double _cut = 24;
  static const double _radius = 14;

  @override
  Path getClip(Size s) {
    final w = s.width;
    final h = s.height;
    return Path()
      ..moveTo(_radius, 0)
      ..lineTo(w - _cut, 0)
      ..lineTo(w, _cut)
      ..lineTo(w, h - _radius)
      ..quadraticBezierTo(w, h, w - _radius, h)
      ..lineTo(_radius, h)
      ..quadraticBezierTo(0, h, 0, h - _radius)
      ..lineTo(0, _radius)
      ..quadraticBezierTo(0, 0, _radius, 0)
      ..close();
  }

  @override
  bool shouldReclip(_CutCornerClipper old) => false;
}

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
      clipper: const _CutCornerClipper(),
      child: InkWell(
        onTap: onTap,
        child: PsMediaFrame(
          gradient: gradients[index % gradients.length],
          imageBytes: item?.imageBytes,
          radius: 0,
          child: item == null
              ? null
              : Stack(
                  children: [
                    if (item.imageBytes == null && item.text.isNotEmpty)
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
