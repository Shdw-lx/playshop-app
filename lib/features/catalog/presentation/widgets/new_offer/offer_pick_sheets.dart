import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer_taxonomy.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

Future<T?> _sheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: builder,
    useSafeArea: true,
  );
}

/// Choix de la catégorie en deux niveaux : renvoie « Mode › Robes ».
Future<String?> showOfferCategorySheet(
  BuildContext context, {
  required bool service,
}) {
  final tree = service ? serviceCategories : productCategories;
  final lang = Localizations.localeOf(context).languageCode;
  final l10n = AppLocalizations.of(context);

  return _sheet<String>(context, (ctx) {
    OfferCategory? parent;
    return StatefulBuilder(
      builder: (ctx, setState) {
        final items = parent?.children ?? tree;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * .85,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: parent == null
                      ? null
                      : IconButton(
                          tooltip: MaterialLocalizations.of(ctx)
                              .backButtonTooltip,
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => setState(() => parent = null),
                        ),
                  title: Text(
                    parent?.label(lang) ?? l10n.offerCategoryTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      for (final c in items)
                        ListTile(
                          title: Text(
                            c.label(lang),
                            style: const TextStyle(color: Colors.white),
                          ),
                          trailing: c.children.isEmpty
                              ? null
                              : const Icon(
                                  Icons.chevron_right_rounded,
                                  color: PsBrand.fieldHint,
                                ),
                          onTap: () {
                            if (c.children.isNotEmpty) {
                              setState(() => parent = c);
                            } else {
                              Navigator.of(ctx).pop(
                                parent == null
                                    ? c.fr
                                    : '${parent!.fr} › ${c.fr}',
                              );
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  });
}

/// Choix des tailles à cocher : renvoie la liste choisie.
/// Choix de tailles ou de portions : des pastilles à cocher par groupe, plus
/// un champ pour ajouter la sienne (pointure 29, par exemple).
Future<List<String>?> showOfferSizesSheet(
  BuildContext context, {
  required String title,
  required List<(String, List<String>)> groups,
  required List<String> current,
}) {
  final l10n = AppLocalizations.of(context);
  const max = 12; // limite du serveur
  final picked = {...current};
  final presets = {for (final g in groups) ...g.$2};
  final custom = [
    for (final s in current)
      if (!presets.contains(s)) s,
  ];
  final input = TextEditingController();

  return _sheet<List<String>>(context, (ctx) {
    return StatefulBuilder(
      builder: (ctx, setState) {
        void add() {
          final v = input.text.trim();
          if (v.isEmpty || picked.length >= max) return;
          if (!presets.contains(v) && !custom.contains(v)) custom.add(v);
          setState(() {
            picked.add(v);
            input.clear();
          });
        }

        Widget chips(List<String> sizes) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in sizes)
              FilterChip(
                label: Text(s),
                selected: picked.contains(s),
                onSelected: (on) => setState(() {
                  if (!on) {
                    picked.remove(s);
                    custom.remove(s);
                  } else if (picked.length < max) {
                    picked.add(s);
                  }
                }),
              ),
          ],
        );

        Widget heading(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
          child: Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: PsBrand.fieldHint,
            ),
          ),
        );

        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              16 + MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                for (final g in groups) ...[heading(g.$1), chips(g.$2)],
                heading(l10n.offerSizesCustomTitle),
                if (custom.isNotEmpty) ...[
                  chips(custom),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: input,
                        maxLength: 12,
                        style: const TextStyle(color: Colors.white),
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'[,;]')),
                        ],
                        decoration: InputDecoration(
                          hintText: l10n.offerSizesCustomHint,
                          counterText: '',
                        ),
                        onSubmitted: (_) => add(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: l10n.offerSizesAdd,
                      onPressed: add,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${picked.length}/$max · ${l10n.offerSizesLimit}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: PsBrand.fieldHint,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                PsGradientButton(
                  label: l10n.offerSizesDone,
                  onPressed: () => Navigator.of(ctx).pop(picked.toList()),
                  expanded: true,
                  gradient: PsBrand.vivid,
                  pill: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  });
}
