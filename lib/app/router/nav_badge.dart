import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Pastille de messages non lus.
class NavBadge extends StatelessWidget {
  const NavBadge(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 16),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        gradient: PsGradients.primaryDeep,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.ps.background, width: 1.5),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}
