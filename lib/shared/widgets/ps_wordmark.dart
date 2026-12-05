import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_text.dart';

/// Logo écrit : « Play » blanc + « Shop » en dégradé, collés (un seul mot).
/// Avec [business], petit « BUSINESS » espacé dessous (nom complet de l'app).
class PsWordmark extends StatelessWidget {
  const PsWordmark({
    super.key,
    this.size = 28,
    this.business = false,
    this.center = true,
  });

  final double size;
  final bool business;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.1,
      letterSpacing: -0.5,
      color: Colors.white,
    );
    return Semantics(
      label: business ? 'PlayShop Business' : 'PlayShop',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: center
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Play', style: base),
                PsGradientText('Shop', style: base),
              ],
            ),
            if (business)
              Text(
                'BUSINESS',
                style: TextStyle(
                  fontSize: size * .3,
                  fontWeight: FontWeight.w700,
                  letterSpacing: size * .12,
                  color: PsBrand.fieldHint,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
