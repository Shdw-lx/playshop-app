import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/shop_labels.dart';

/// Activité de la boutique : les catégories viennent du serveur.
class ShopCategoryPicker extends ConsumerWidget {
  const ShopCategoryPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.enabled,
  });

  final ShopCategory? selected;
  final ValueChanged<ShopCategory> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(shopCategoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            l10n.shopCategoryTitle,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: PsBrand.fieldHint,
            ),
          ),
        ),
        categories.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Row(
            children: [
              Expanded(
                child: Text(
                  l10n.shopCategoriesError,
                  style: const TextStyle(color: PsBrand.bodyText),
                ),
              ),
              TextButton(
                onPressed: () => ref.invalidate(shopCategoriesProvider),
                child: Text(l10n.shopCategoriesRetry),
              ),
            ],
          ),
          data: (list) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in list)
                _Pill(
                  label: c.label(l10n),
                  selected: c.id == selected?.id,
                  onTap: enabled ? () => onChanged(c) : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: PsDurations.panel,
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: selected ? PsBrand.vivid : null,
              color: selected ? null : PsBrand.fieldFill,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? Colors.transparent : PsBrand.fieldBorder,
              ),
            ),
            child: ExcludeSemantics(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
