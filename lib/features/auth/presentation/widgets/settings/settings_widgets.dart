import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Un groupe de lignes de réglages avec son titre.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 22, 8, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .3,
                  color: PsBrand.fieldHint,
                ),
              ),
            ),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: PsBrand.cardFill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PsBrand.fieldBorder),
            ),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 54,
                      color: PsBrand.fieldBorder,
                    ),
                  rows[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Une ligne : icône, libellé, valeur actuelle éventuelle, chevron.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? value;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? PsBrand.error : Colors.white;
    return Semantics(
      button: true,
      label: value == null ? label : '$label, $value',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            spacing: 14,
            children: [
              Icon(icon, size: 22, color: color),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              if (value != null)
                Text(
                  value!,
                  style: const TextStyle(fontSize: 14, color: PsBrand.bodyText),
                ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: PsBrand.fieldHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
