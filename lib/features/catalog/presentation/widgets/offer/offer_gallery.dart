import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Photos du produit en plein cadre : on glisse, ou on touche une flèche.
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

  void _go(int i) => widget.controller.animateToPage(
    i,
    duration: PsDurations.screen,
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final p = context.ps;
    if (photos.isEmpty) {
      return PsMediaFrame(gradient: PsBrand.fallbackMedia, radius: 0);
    }
    final multi = photos.length > 1;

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
        // Voile en haut (boutons lisibles) et fondu en bas (vers le fond).
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 140,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [const Color(0x73000000), Colors.transparent],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 90,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [p.background.withValues(alpha: 0), p.background],
                ),
              ),
            ),
          ),
        ),
        if (multi) ...[
          if (_page > 0)
            Positioned(
              left: 12,
              top: 0,
              bottom: 0,
              child: Center(
                child: _Arrow(Icons.chevron_left_rounded, () => _go(_page - 1)),
              ),
            ),
          if (_page < photos.length - 1)
            Positioned(
              right: 12,
              top: 0,
              bottom: 0,
              child: Center(
                child: _Arrow(
                  Icons.chevron_right_rounded,
                  () => _go(_page + 1),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 4,
            child: Text(
              AppLocalizations.of(context)
                  .offerPhotoCounter(_page + 1, photos.length),
              textAlign: TextAlign.center,
              style: PsText.caption.copyWith(
                fontWeight: FontWeight.w500,
                color: p.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow(this.icon, this.onTap);

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Material(
        color: const Color(0x942B2D37),
        shape: const CircleBorder(side: BorderSide(color: Color(0x1AFFFFFF))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 24, color: context.ps.textPrimary),
          ),
        ),
      ),
    );
  }
}
