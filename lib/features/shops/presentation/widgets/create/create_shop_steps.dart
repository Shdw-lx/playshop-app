import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/shop_category_picker.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/shop_illustration.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/shop_kind_picker.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/shop_step_heading.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';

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
        ShopStepHeading(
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
  final ValueChanged<ShopCategory> onCategory;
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
          ShopStepHeading(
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
          ShopCategoryPicker(
            selected: category,
            onChanged: onCategory,
            enabled: enabled,
          ),
        ],
      ),
    );
  }
}
