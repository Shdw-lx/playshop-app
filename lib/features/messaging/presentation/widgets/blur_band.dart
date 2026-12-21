import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Bande sombre et floutée (verre dépoli) pour l'en-tête d'une conversation.
/// Elle couvre aussi la zone de la barre d'état.
class BlurBand extends StatelessWidget {
  const BlurBand({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0x990B0826),
            border: Border(bottom: BorderSide(color: PsColors.white12)),
          ),
          child: Padding(
            padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
            child: child,
          ),
        ),
      ),
    );
  }
}
