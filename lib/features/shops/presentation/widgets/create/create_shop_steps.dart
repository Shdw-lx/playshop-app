import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/shop_illustration.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/shop_kind_picker.dart';
import 'package:playshop_app/features/shops/presentation/widgets/shop_labels.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';

class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14.5,
            height: 1.45,
            color: PsBrand.bodyText,
          ),
        ),
      ],
    );
  }
}

/// Étape 1 : type de boutique.
class ShopKindStep extends StatelessWidget {
  const ShopKindStep({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ShopKind selected;
  final ValueChanged<ShopKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const ShopIllustration(size: 130),
        const SizedBox(height: 12),
        _Heading(
          title: l10n.createShopKindTitle,
          body: l10n.createShopKindBody,
        ),
        const SizedBox(height: 22),
        ShopKindPicker(selected: selected, onChanged: onChanged),
        const SizedBox(height: 16),
        Text(
          l10n.createShopKindHint,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12.5, color: PsBrand.fieldHint),
        ),
      ],
    );
  }
}

/// Étape 2 : nom, description, activité.
class ShopDetailsStep extends StatelessWidget {
  const ShopDetailsStep({
    super.key,
    required this.formKey,
    required this.name,
    required this.description,
    required this.category,
    required this.onCategory,
    required this.enabled,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController name;
  final TextEditingController description;
  final ShopCategory? category;
  final ValueChanged<ShopCategory?> onCategory;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(
            title: l10n.createShopDetailsTitle,
            body: l10n.createShopDetailsBody,
          ),
          const SizedBox(height: 22),
          PsTextField(
            controller: name,
            hint: l10n.shopNameHint,
            icon: Icons.storefront_outlined,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
            enabled: enabled,
            validator: (v) => Validators.required(v)?.message(l10n),
          ),
          const SizedBox(height: 10),
          PsTextField(
            controller: description,
            hint: l10n.shopDescriptionHint,
            icon: Icons.notes_rounded,
            maxLines: 4,
            minLines: 3,
            maxLength: 160,
            textCapitalization: TextCapitalization.sentences,
            enabled: enabled,
          ),
          const SizedBox(height: 14),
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in ShopCategory.values)
                _CategoryPill(
                  label: c.label(l10n),
                  selected: c == category,
                  onTap: enabled
                      ? () => onCategory(c == category ? null : c)
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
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

/// Étape 3 : où trouver la boutique.
class ShopPlaceStep extends StatelessWidget {
  const ShopPlaceStep({
    super.key,
    required this.formKey,
    required this.city,
    required this.area,
    required this.country,
    required this.enabled,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController city;
  final TextEditingController area;
  final TextEditingController country;
  final bool enabled;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(
            title: l10n.createShopPlaceTitle,
            body: l10n.createShopPlaceBody,
          ),
          const SizedBox(height: 22),
          PsTextField(
            controller: city,
            hint: l10n.shopCityHint,
            icon: Icons.location_city_outlined,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
            enabled: enabled,
            validator: (v) => Validators.required(v)?.message(l10n),
          ),
          const SizedBox(height: 10),
          PsTextField(
            controller: area,
            hint: l10n.shopAreaHint,
            icon: Icons.place_outlined,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
            enabled: enabled,
          ),
          const SizedBox(height: 10),
          PsTextField(
            controller: country,
            hint: l10n.shopCountryHint,
            icon: Icons.public_rounded,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
            enabled: enabled,
            onSubmitted: (_) => onSubmit(),
          ),
        ],
      ),
    );
  }
}
