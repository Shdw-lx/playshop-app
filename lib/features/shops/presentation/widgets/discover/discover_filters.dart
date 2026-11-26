import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_kind_picker.dart';
import 'package:playshop_app/features/shops/data/discover_providers.dart';
import 'package:playshop_app/features/shops/data/discover_filter.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_filter_sheet.dart';

/// Filtres de la maquette 10 : Tout / Produits / Services / Gastronomie.
class DiscoverFilters extends ConsumerWidget {
  const DiscoverFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(discoverQueryProvider).kind;
    final notifier = ref.read(discoverQueryProvider.notifier);

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _Chip(
            label: l10n.discoverFilters,
            selected: ref.watch(discoverFilterProvider).isActive,
            onTap: () => showDiscoverFilterSheet(context),
          ),
          _Chip(
            label: l10n.discoverAll,
            selected: selected == null,
            onTap: () => notifier.setKind(null),
          ),
          for (final kind in OfferKind.values)
            _Chip(
              label: offerKindLabel(kind, l10n),
              selected: selected == kind,
              onTap: () => notifier.setKind(kind),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: PsDurations.panel,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: selected ? PsBrand.vivid : null,
              color: selected ? null : PsBrand.fieldFill,
              border: selected ? null : Border.all(color: PsBrand.fieldBorder),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : PsBrand.bodyText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
