import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_kind_picker.dart';
import 'package:playshop_app/features/shops/data/discover_filter.dart';
import 'package:playshop_app/features/shops/data/discover_providers.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_filter_sheet.dart';
import 'package:playshop_app/shared/widgets/ps_chip.dart';

/// Filtres : Filtres / Tout / Produits / Services / Gastronomie.
class DiscoverFilters extends ConsumerWidget {
  const DiscoverFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(discoverQueryProvider).kind;
    final notifier = ref.read(discoverQueryProvider.notifier);

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          PsChip(
            label: l10n.discoverFilters,
            selected: ref.watch(discoverFilterProvider).isActive,
            onTap: () => showDiscoverFilterSheet(context),
          ),
          const SizedBox(width: 8),
          PsChip(
            label: l10n.discoverAll,
            selected: selected == null,
            onTap: () => notifier.setKind(null),
          ),
          for (final kind in OfferKind.values) ...[
            const SizedBox(width: 8),
            PsChip(
              label: offerKindLabel(kind, l10n),
              selected: selected == kind,
              onTap: () => notifier.setKind(kind),
            ),
          ],
        ],
      ),
    );
  }
}
