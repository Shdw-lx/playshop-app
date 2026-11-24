import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Titre et phrase d'introduction d'une étape de création / modification.
class ShopStepHeading extends StatelessWidget {
  const ShopStepHeading({super.key, required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14.5,
            height: 1.45,
            color: PsBrand.bodyText,
          ),
        ),
      ],
    );
  }
}
