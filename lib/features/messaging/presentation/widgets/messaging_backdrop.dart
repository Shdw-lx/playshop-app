import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Fond des écrans de messagerie : dégradé nuit, halos violet/bleu et icônes
/// shopping vibrantes en quinconce. `icons: false` pour un fond sans icônes.
class MessagingBackdrop extends StatelessWidget {
  const MessagingBackdrop({super.key, required this.child, this.icons = true});

  final Widget child;
  final bool icons;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ExcludeSemantics(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _BackdropPainter()),
            ),
          ),
        ),
        if (icons)
          const ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _IconsPainter()),
              ),
            ),
          ),
        child,
      ],
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D0830), Color(0xFF070518), Color(0xFF0A0B2E)],
        ).createShader(rect),
    );

    void glow(Offset c, double r, Color color) => canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(colors: [color, color.withAlpha(0)])
            .createShader(Rect.fromCircle(center: c, radius: r)),
    );
    glow(Offset(w * .05, h * .02), w * .9, const Color(0x667B3FE4));
    glow(Offset(w * .95, h * .45), w * .8, const Color(0x332F6BFF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

const _icons = <IconData>[
  Icons.shopping_bag_outlined,
  Icons.checkroom_rounded,
  Icons.storefront_outlined,
  Icons.sell_outlined,
  Icons.watch_outlined,
  Icons.card_giftcard_rounded,
  Icons.phone_iphone_rounded,
  Icons.diamond_outlined,
  Icons.headphones_outlined,
  Icons.local_mall_outlined,
  Icons.favorite_border_rounded,
  Icons.dry_cleaning_outlined,
];

/// Violet, bleu, magenta : les couleurs du dégradé PlayShop, à ~45 %.
const _palette = <Color>[
  Color(0x738B5CF6),
  Color(0x733B82F6),
  Color(0x73EC4899),
];

class _IconsPainter extends CustomPainter {
  const _IconsPainter();

  static const _cellW = 84.0;
  static const _cellH = 80.0;

  @override
  void paint(Canvas canvas, Size size) {
    final cols = math.max(1, (size.width / _cellW).floor());
    final margin = (size.width - cols * _cellW) / 2;
    final rows = (size.height / _cellH).ceil();

    for (var r = 0; r < rows; r++) {
      final odd = r.isOdd;
      for (var c = 0; c <= cols; c++) {
        final cx = margin + _cellW * (c + (odd ? 0 : .5));
        if (cx < 18 || cx > size.width - 18) continue;
        final cy = _cellH * (r + .5) + 14;

        final jx = (((r * 7 + c * 13) % 9) - 4) * 2.0;
        final jy = (((r * 11 + c * 5) % 9) - 4) * 2.0;

        final icon = _icons[(r * 5 + c * 3 + r * c) % _icons.length];
        final fontSize = 30.0 + ((r + c) % 2) * 6;
        final angle = (((r * 3 + c * 5) % 7) - 3) * .2;

        final tp = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              fontSize: fontSize,
              color: _palette[(r * 2 + c) % _palette.length],
            ),
          ),
        )..layout();

        canvas
          ..save()
          ..translate(cx + jx, cy + jy)
          ..rotate(angle)
          ..translate(-tp.width / 2, -tp.height / 2);
        tp.paint(canvas, Offset.zero);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
