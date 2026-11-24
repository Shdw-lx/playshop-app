import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/shop_step_heading.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_country_field.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';

/// Étape 3 : où trouver la boutique.
class ShopPlaceStep extends StatelessWidget {
  const ShopPlaceStep({
    super.key,
    required this.formKey,
    required this.city,
    required this.area,
    required this.country,
    required this.enabled,
    required this.onCountry,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController city;
  final TextEditingController area;
  final TextEditingController country;
  final bool enabled;
  final ValueChanged<String> onCountry;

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
          PsCountryField(
            controller: country,
            hint: l10n.shopCountryHint,
            enabled: enabled,
            onPicked: onCountry,
            validator: (v) => Validators.required(v)?.message(l10n),
          ),
        ],
      ),
    );
  }
}
