import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Une carte de paramètre (maquette 42) : pastille d'icône, titre, sous-titre.
/// [selected] met en évidence la section ouverte dans le panneau de droite.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.destructive = false,
    this.selected = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool destructive;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    final accent = destructive ? PsBrand.error : Colors.white;

    return Semantics(
      button: true,
      selected: selected,
      label: [title, ?subtitle].join(', '),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF211C52) : PsBrand.fieldFill,
            borderRadius: radius,
            border: Border.all(
              color: selected ? PsBrand.fieldBorderFocus : PsBrand.fieldBorder,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                spacing: 14,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: destructive ? null : PsBrand.vivid,
                      color: destructive ? const Color(0x33FF5A5F) : null,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: accent, size: 24),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: PsBrand.bodyText,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: PsBrand.bodyText,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
