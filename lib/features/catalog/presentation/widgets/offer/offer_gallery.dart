import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Photos du produit : on glisse, ou on touche un point (utile sur ordinateur).
class OfferGallery extends StatefulWidget {
  const OfferGallery({
    super.key,
    required this.photos,
    required this.controller,
    this.onPage,
  });

  final List<String> photos;
  final PageController controller;
  final ValueChanged<int>? onPage;

  @override
  State<OfferGallery> createState() => _OfferGalleryState();
}

class _OfferGalleryState extends State<OfferGallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    if (photos.isEmpty) {
      return PsMediaFrame(gradient: PsBrand.fallbackMedia, radius: 0);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: widget.controller,
          itemCount: photos.length,
          onPageChanged: (i) {
            setState(() => _page = i);
            widget.onPage?.call(i);
          },
          itemBuilder: (_, i) => PsMediaFrame(
            gradient: PsBrand.fallbackMedia,
            imageUrl: photos[i],
            radius: 0,
          ),
        ),
        // Voile en haut pour garder les boutons lisibles.

        if (photos.length > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < photos.length; i++)
                  InkResponse(
                    onTap: () => widget.controller.animateToPage(
                      i,
                      duration: PsDurations.screen,
                      curve: Curves.easeOut,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: AnimatedContainer(
                        duration: PsDurations.panel,
                        width: i == _page ? 18 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: i == _page ? Colors.white : Colors.white54,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
