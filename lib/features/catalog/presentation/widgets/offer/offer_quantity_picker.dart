import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Quantité : − 1 +, dans le même style que les tailles.
class OfferQuantityPicker extends StatelessWidget {
  const OfferQuantityPicker({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.max = 99,
  });

  final int quantity;
  final ValueChanged<int> onChanged;
  final int max;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.offerQuantityLabel,
          style: const TextStyle(fontSize: 13, color: PsBrand.fieldHint),
        ),
        const SizedBox(height: 4),
        Semantics(
          label: '${l10n.offerQuantityLabel}, $quantity',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Step(
                icon: Icons.remove_rounded,
                label: l10n.offerQuantityLess,
                enabled: quantity > 1,
                onTap: () => onChanged(quantity - 1),
              ),
              SizedBox(
                width: 56,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: PsDurations.icon,
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Text(
                      '$quantity',
                      key: ValueKey(quantity),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              _Step(
                icon: Icons.add_rounded,
                label: l10n.offerQuantityMore,
                enabled: quantity < max,
                onTap: () => onChanged(quantity + 1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Container(
            width: 40,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: PsBrand.fieldFill,
              border: Border.all(color: PsBrand.fieldBorder),
            ),
            child: Icon(
              icon,
              size: 20,
              color: enabled ? Colors.white : Colors.white24,
            ),
          ),
        ),
      ),
    );
  }
}
