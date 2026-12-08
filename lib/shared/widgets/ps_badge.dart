import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';

enum PsBadgeTone { accent, success }

/// Petite pilule d'information posée sur une photo (« Nouveau »…).
class PsBadge extends StatelessWidget {
  const PsBadge(this.label, {super.key, this.tone = PsBadgeTone.accent});

  final String label;
  final PsBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final color = tone == PsBadgeTone.success ? p.success : p.accent;

    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        color: Color.alphaBlend(
          color.withValues(alpha: 0.38),
          const Color(0x99000000),
        ),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        label,
        style: PsText.caption.copyWith(
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
