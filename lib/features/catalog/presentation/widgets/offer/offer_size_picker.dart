import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Choix de la taille : petits carrés S, M, L, XL…
class OfferSizePicker extends StatelessWidget {
  const OfferSizePicker({
    super.key,
    required this.sizes,
    required this.selected,
    required this.onChanged,
  });

  final List<String> sizes;
  final String? selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.offerSizeLabel,
          style: const TextStyle(fontSize: 13, color: PsBrand.fieldHint),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          children: [
            for (final size in sizes)
              Semantics(
                button: true,
                selected: size == selected,
                label: size,
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onChanged(size),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: AnimatedContainer(
                      duration: PsDurations.panel,
                      width: 40,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: size == selected ? PsBrand.vivid : null,
                        color: size == selected ? null : PsBrand.fieldFill,
                        border: size == selected
                            ? null
                            : Border.all(color: PsBrand.fieldBorder),
                      ),
                      child: Text(
                        size,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: size == selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
