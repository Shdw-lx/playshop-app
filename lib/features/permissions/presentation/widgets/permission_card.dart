import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Une autorisation avec son interrupteur (maquette 29).
class PermissionCard extends StatelessWidget {
  const PermissionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: PsGlass.fill,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: PsGlass.border),
        ),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [PsGlass.haloViolet, PsGlass.haloBlue],
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 25),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    style: PsText.bodyStrong.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  Text(
                    body,
                    style: PsText.caption.copyWith(color: p.textSecondary),
                  ),
                ],
              ),
            ),
            Semantics(
              label: title,
              child: Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: PsGlass.haloViolet,
                activeThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFF2B2D37),
                inactiveThumbColor: Colors.white,
                trackOutlineColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
