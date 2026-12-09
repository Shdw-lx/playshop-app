import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/shops/data/discover_filter.dart';
import 'package:playshop_app/features/shops/data/discover_providers.dart';
import 'package:playshop_app/shared/utils/format_price.dart';
import 'package:playshop_app/shared/widgets/ps_button.dart';
import 'package:playshop_app/shared/widgets/ps_chip.dart';
import 'package:playshop_app/shared/widgets/ps_glass_card.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';

Future<void> showDiscoverFilterSheet(BuildContext context) =>
    showPsSheet<void>(context, builder: (_) => const _FilterSheet());

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late DiscoverFilter _draft = ref.read(discoverFilterProvider);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final locale = Localizations.localeOf(context).languageCode;
    final query = ref.watch(discoverQueryProvider);
    final offers = ref.watch(offersProvider(query)).value ?? const <Offer>[];
    final heading = PsText.bodyStrong.copyWith(color: p.textPrimary);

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
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Semantics(
              header: true,
              child: Text(
                l10n.discoverFilters,
                style: PsText.section.copyWith(color: p.textPrimary),
              ),
            ),
          ),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(l10n.discoverCategories, style: heading),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in categories)
                  PsChip(
                    label: c,
                    selected: _draft.category == c,
                    onTap: () => setState(
                      () => _draft = _draft.withCategory(
                        _draft.category == c ? null : c,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (top > 0) ...[
            const SizedBox(height: 24),
            Text(l10n.discoverPrice, style: heading),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: p.accentBlue,
                inactiveTrackColor: const Color(0x1FFFFFFF),
                thumbColor: Colors.white,
                overlayColor: p.accent.withValues(alpha: 0.2),
                rangeThumbShape: const RoundRangeSliderThumbShape(
                  enabledThumbRadius: 11,
                ),
                rangeTrackShape: const RoundedRectRangeSliderTrackShape(),
              ),
              child: RangeSlider(
                values: range,
                min: 0,
                max: top.toDouble(),
                semanticFormatterCallback: money,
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
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  money(range.start),
                  style: PsText.secondary.copyWith(color: p.textSecondary),
                ),
                Text(
                  money(range.end),
                  style: PsText.secondary.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          _SwitchRow(
            label: l10n.discoverOnlyAvailable,
            value: _draft.onlyAvailable,
            onChanged: (v) => setState(() => _draft = _draft.withAvailable(v)),
          ),
          const SizedBox(height: 24),
          PsButton(
            label: l10n.discoverShowResults(_draft.apply(offers).length),
            onPressed: () {
              ref.read(discoverFilterProvider.notifier).set(_draft);
              Navigator.of(context).pop();
            },
          ),
          Center(
            child: TextButton(
              onPressed: () => setState(() => _draft = const DiscoverFilter()),
              child: Text(
                l10n.discoverReset,
                style: PsText.bodyStrong.copyWith(color: p.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ligne de verre avec un interrupteur (lue d'un seul bloc par TalkBack).
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;

    return MergeSemantics(
      child: PsGlassCard(
        radius: 20,
        padding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
        onTap: () => onChanged(!value),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: PsText.bodyStrong.copyWith(color: p.textPrimary),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              thumbColor: const WidgetStatePropertyAll(Colors.white),
              activeTrackColor: p.accent,
              inactiveTrackColor: const Color(0x33FFFFFF),
              trackOutlineColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
