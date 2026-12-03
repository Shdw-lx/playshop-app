import 'package:flutter/material.dart';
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
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PsBrand.fieldFill,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: PsBrand.fieldBorder),
        ),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: PsBrand.vivid,
                borderRadius: BorderRadius.circular(14),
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
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    body,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: PsBrand.bodyText,
                    ),
                  ),
                ],
              ),
            ),
            Semantics(
              label: title,
              child: Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: const Color(0xFF7B3FE4),
                activeThumbColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
