import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Choix de la taille : pilules S, M, L, XL… La choisie est claire.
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
    final p = context.ps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.offerSizeLabel,
          style: PsText.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: p.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final size in sizes)
              Semantics(
                button: true,
                selected: size == selected,
                label: size,
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(19),
                  onTap: () => onChanged(size),
                  child: AnimatedContainer(
                    duration: PsDurations.panel,
                    constraints: const BoxConstraints(minWidth: 58),
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(19),
                      color: size == selected
                          ? const Color(0xFFF8FAFC)
                          : const Color(0xB32B2D37),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        size,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.bodyStrong.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: size == selected
                              ? const Color(0xFF0B0B0F)
                              : p.textPrimary,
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
