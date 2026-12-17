import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_frame.dart';

/// Plusieurs photos : glisser, flèches gauche et droite, points.
class ImmersiveCarousel extends StatefulWidget {
  const ImmersiveCarousel({
    super.key,
    required this.postId,
    required this.urls,
  });

  final String postId;
  final List<String> urls;

  @override
  State<ImmersiveCarousel> createState() => _ImmersiveCarouselState();
}

class _ImmersiveCarouselState extends State<ImmersiveCarousel> {
  final _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _go(int delta) => _page.animateToPage(
    _index + delta,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = widget.urls.length - 1;

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _page,
          itemCount: widget.urls.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => ImmersiveMedia(
            id: i == 0 ? widget.postId : '${widget.postId}#$i',
            url: widget.urls[i],
          ),
        ),
        Align(
          alignment: const Alignment(0, .55),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i <= last; i++)
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _index ? Colors.white : Colors.white38,
                  ),
                ),
            ],
          ),
        ),
        if (_index > 0)
          _Arrow(
            alignment: const Alignment(-1, -.55),
            icon: Icons.chevron_left_rounded,
            label: l10n.carouselPrevious,
            left: true,
            onTap: () => _go(-1),
          ),
        if (_index < last)
          _Arrow(
            alignment: const Alignment(1, -.55),
            icon: Icons.chevron_right_rounded,
            label: l10n.carouselNext,
            left: false,
            onTap: () => _go(1),
          ),
      ],
    );
  }
}

/// Onglet collé au bord de l'écran (pas un rond, pour ne pas être pris pour
/// une action de la colonne de droite).
class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.alignment,
    required this.icon,
    required this.label,
    required this.left,
    required this.onTap,
  });

  final Alignment alignment;
  final IconData icon;
  final String label;
  final bool left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(22);
    final shape = RoundedRectangleBorder(
      borderRadius: left
          ? const BorderRadius.horizontal(right: r)
          : const BorderRadius.horizontal(left: r),
    );
    return Align(
      alignment: alignment,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.black38,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            // Un double tap sur la flèche ne doit pas « aimer » la publication.
            onDoubleTap: () {},
            child: SizedBox(
              width: 30,
              height: 64,
              child: Icon(icon, color: Colors.white, size: 26),
            ),
          ),
        ),
      ),
    );
  }
}
