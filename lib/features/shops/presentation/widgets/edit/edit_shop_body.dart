import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_form.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_steps.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/shop_place_step.dart';
import 'package:playshop_app/features/shops/presentation/widgets/edit/shop_image_slot.dart';

/// Contenu de « Modifier ma boutique » : images, présentation, lieu et le
/// bouton « Enregistrer ». L'état (images choisies, envoi) reste dans l'écran.
class EditShopBody extends StatelessWidget {
  const EditShopBody({
    super.key,
    required this.shop,
    required this.form,
    required this.cover,
    required this.logo,
    required this.dropCover,
    required this.dropLogo,
    required this.saving,
    required this.error,
    required this.onPickCover,
    required this.onPickLogo,
    required this.onRemoveCover,
    required this.onRemoveLogo,
    required this.onCategory,
    required this.onSave,
  });

  final Shop shop;
  final CreateShopForm form;
  final Uint8List? cover;
  final Uint8List? logo;
  final bool dropCover;
  final bool dropLogo;
  final bool saving;
  final String? error;
  final VoidCallback onPickCover;
  final VoidCallback onPickLogo;
  final VoidCallback onRemoveCover;
  final VoidCallback onRemoveLogo;
  final ValueChanged<ShopCategory> onCategory;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShopImageSlot(
                  label: l10n.shopCoverLabel,
                  aspectRatio: 16 / 7,
                  bytes: cover,
                  url: dropCover ? null : shop.bannerUrl,
                  enabled: !saving,
                  onPick: onPickCover,
                  onRemove: onRemoveCover,
                ),
                const SizedBox(height: 14),
                ShopImageSlot(
                  label: l10n.shopLogoLabel,
                  aspectRatio: 1,
                  width: 120,
                  bytes: logo,
                  url: dropLogo ? null : shop.logoUrl,
                  enabled: !saving,
                  onPick: onPickLogo,
                  onRemove: onRemoveLogo,
                ),
                const SizedBox(height: 24),
                ShopDetailsStep(
                  formKey: form.detailsKey,
                  name: form.name,
                  description: form.description,
                  category: form.category,
                  onCategory: onCategory,
                  enabled: !saving,
                ),
                const SizedBox(height: 24),
                ShopPlaceStep(
                  formKey: form.placeKey,
                  city: form.city,
                  area: form.area,
                  country: form.country,
                  enabled: !saving,
                  onCountry: (code) => form.countryCode = code,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthErrorBanner(message: error),
              AuthSubmitButton(
                label: l10n.editSave,
                onPressed: onSave,
                loading: saving,
                showArrow: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
