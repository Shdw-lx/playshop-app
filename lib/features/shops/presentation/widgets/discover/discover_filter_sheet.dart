import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/shops/data/discover_filter.dart';
import 'package:playshop_app/features/shops/data/discover_providers.dart';
import 'package:playshop_app/shared/utils/format_price.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

Future<void> showDiscoverFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _FilterSheet(),
  );
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late DiscoverFilter _draft = ref.read(discoverFilterProvider);

  static const _title = TextStyle(
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final query = ref.watch(discoverQueryProvider);
    final offers = ref.watch(offersProvider(query)).value ?? const <Offer>[];

    final categories =
        offers
            .map((o) => DiscoverFilter.rootCategory(o.category))
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();

    // Un curseur de prix n'a de sens que si toutes les offres ont la même
    // devise (on ne compare pas des FCFA et des CAD).
    final currencies = offers.map((o) => o.currency).toSet();
    final single = currencies.length == 1 ? currencies.first : null;
    final highest = offers.fold<int>(0, (m, o) => o.price > m ? o.price : m);
    final step = switch (single) {
      null || OfferCurrency.xaf =>
        highest <= 20000 ? 500 : (highest <= 100000 ? 1000 : 5000),
      _ => highest <= 100 ? 1 : (highest <= 1000 ? 5 : 25),
    };
    final top = single == null ? 0 : (highest / step).ceil() * step;
    String money(num v) => formatPrice(
      v.round(),
      currencyCode: (single ?? OfferCurrency.xaf).code,
      locale: locale,
    );
    int snap(double v) => (v / step).round() * step;

    final range = RangeValues(
      (_draft.minPrice ?? 0).clamp(0, top).toDouble(),
      (_draft.maxPrice ?? top).clamp(0, top).toDouble(),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.discoverFilters,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => _draft = const DiscoverFilter()),
                child: Text(l10n.discoverReset),
              ),
            ],
          ),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l10n.discoverCategories, style: _title),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in categories)
                  ChoiceChip(
                    label: Text(c),
                    selected: _draft.category == c,
                    showCheckmark: false,
                    selectedColor: PsBrand.link,
                    backgroundColor: PsBrand.fieldFill,
                    side: const BorderSide(color: PsBrand.fieldBorder),
                    labelStyle: TextStyle(
                      color: _draft.category == c
                          ? Colors.white
                          : PsBrand.bodyText,
                    ),
                    onSelected: (on) => setState(
                      () => _draft = _draft.withCategory(on ? c : null),
                    ),
                  ),
              ],
            ),
          ],
          if (top > 0) ...[
            const SizedBox(height: 16),
            Text(l10n.discoverPrice, style: _title),
            RangeSlider(
              values: range,
              min: 0,
              max: top.toDouble(),
              activeColor: PsBrand.link,
              inactiveColor: PsBrand.fieldBorder,
              onChanged: (v) {
                final lo = snap(v.start);
                final hi = snap(v.end);
                setState(
                  () => _draft = _draft.withPrice(
                    lo <= 0 ? null : lo,
                    hi >= top ? null : hi,
                  ),
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  money(range.start),
                  style: const TextStyle(color: PsBrand.bodyText),
                ),
                Text(
                  money(range.end),
                  style: const TextStyle(color: PsBrand.bodyText),
                ),
              ],
            ),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeTrackColor: PsBrand.link,
            title: Text(
              l10n.discoverOnlyAvailable,
              style: const TextStyle(color: Colors.white),
            ),
            value: _draft.onlyAvailable,
            onChanged: (v) => setState(() => _draft = _draft.withAvailable(v)),
          ),
          const SizedBox(height: 8),
          PsGradientButton(
            label: l10n.discoverShowResults(_draft.apply(offers).length),
            onPressed: () {
              ref.read(discoverFilterProvider.notifier).set(_draft);
              Navigator.of(context).pop();
            },
            expanded: true,
            gradient: PsBrand.vivid,
            pill: true,
          ),
        ],
      ),
    );
  }
}
