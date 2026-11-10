import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/shop_labels.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Les trois types de boutique, côte à côte.
class ShopKindPicker extends StatelessWidget {
  const ShopKindPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ShopKind selected;
  final ValueChanged<ShopKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const kinds = ShopKind.values;
    return SizedBox(
      height: 168,
      child: Row(
        children: [
          for (var i = 0; i < kinds.length; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == kinds.length - 1 ? 0 : 10),
                child: _KindCard(
                  kind: kinds[i],
                  l10n: l10n,
                  selected: kinds[i] == selected,
                  onTap: () => onChanged(kinds[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KindCard extends StatelessWidget {
  const _KindCard({
    required this.kind,
    required this.l10n,
    required this.selected,
    required this.onTap,
  });

  final ShopKind kind;
  final AppLocalizations l10n;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = kind.label(l10n);
    final description = kind.description(l10n);

    return Semantics(
      button: true,
      selected: selected,
      label: '$label. $description',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: AnimatedContainer(
            duration: PsDurations.panel,
            decoration: BoxDecoration(
              color: selected
                  ? PsBrand.violet.withValues(alpha: .16)
                  : PsBrand.fieldFill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? PsBrand.fieldBorderFocus
                    : PsBrand.fieldBorder,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: ExcludeSemantics(
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 8, 10),
                    child: Column(
                      children: [
                        PsIcon(kind.iconName, size: 34),
                        const SizedBox(height: 12),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            height: 1.3,
                            color: PsBrand.fieldHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: AnimatedScale(
                      scale: selected ? 1 : 0,
                      duration: PsDurations.panel,
                      curve: Curves.easeOutBack,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: PsBrand.vivid,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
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
