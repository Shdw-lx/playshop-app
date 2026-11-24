import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Ligne « raccourci » : icône, titre, sous-titre et chevron.
class PsShortcutRow extends StatelessWidget {
  const PsShortcutRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: PsBrand.fieldFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: PsBrand.fieldBorder),
          ),
          child: Row(
            children: [
              Icon(icon, color: PsBrand.amber),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PsBrand.fieldHint,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: PsBrand.fieldHint),
            ],
          ),
        ),
      ),
    );
  }
}
