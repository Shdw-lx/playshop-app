import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Bouton principal PlayShop (dégradé).
class PsGradientButton extends StatelessWidget {
  const PsGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.expanded = true,
    this.gradient = PsGradients.primary,
    this.pill = false,
    this.trailingIcon,
  });

  final String label;

  /// Null = désactivé (action impossible).
  final VoidCallback? onPressed;
  final bool expanded;
  final Gradient gradient;

  /// Extrémités complètement arrondies.
  final bool pill;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(pill ? PsRadius.pill : PsRadius.lg);

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(gradient: gradient, borderRadius: radius),
            child: InkWell(
              borderRadius: radius,
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: PsSizes.buttonHeight,
                  minWidth: expanded ? double.infinity : 0,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PsSpacing.xl,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        if (trailingIcon != null) ...[
                          const SizedBox(width: PsSpacing.sm),
                          Icon(trailingIcon, size: 20, color: Colors.white),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
