import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_kind_picker.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_photos_field.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_pick_field.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_pick_sheets.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_service_fields.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_text_field.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_variants_field.dart';

/// Tous les champs du formulaire, adaptés au type d'offre.
class OfferFormFields extends StatelessWidget {
  const OfferFormFields({
    super.key,
    required this.name,
    required this.category,
    required this.price,
    required this.sizes,
    required this.kind,
    required this.onKind,
    required this.trackStock,
    required this.onTrackStock,
    required this.photos,
    required this.onAddPhoto,
    required this.onRemovePhoto,
    required this.photoError,
    required this.stock,
  });

  final TextEditingController name;
  final TextEditingController category;
  final TextEditingController price;
  final TextEditingController sizes;
  final OfferKind kind;
  final ValueChanged<OfferKind> onKind;
  final bool trackStock;
  final ValueChanged<bool> onTrackStock;
  final List<Uint8List> photos;
  final VoidCallback onAddPhoto;
  final ValueChanged<int> onRemovePhoto;
  final bool photoError;
  final TextEditingController stock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final service = kind == OfferKind.service;
    String? required(String? v) =>
        (v ?? '').trim().isEmpty ? l10n.offerFieldRequired : null;
    String? validPrice(String? v) {
      final n = int.tryParse((v ?? '').trim());
      return (n == null || n <= 0) ? l10n.offerPriceInvalid : null;
    }

    String? validStock(String? v) =>
        int.tryParse((v ?? '').trim()) == null ? l10n.offerStockInvalid : null;
    const gap = SizedBox(height: 16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OfferKindPicker(
          selected: kind,
          onChanged: (k) {
            // Catégories et variantes d'un type ne valent pas pour un autre.
            if (k != kind) {
              category.clear();
              sizes.clear();
            }
            onKind(k);
          },
        ),
        gap,
        OfferTextField(
          label: l10n.newOfferNameLabel,
          hint: l10n.newOfferNameHint,
          controller: name,
          validator: required,
        ),
        gap,
        OfferPickField(
          label: l10n.newOfferCategoryLabel,
          hint: l10n.newOfferCategoryHint,
          controller: category,
          validator: required,
          onTap: () async {
            final v = await showOfferCategorySheet(context, service: service);
            if (v != null) category.text = v;
          },
        ),
        gap,
        OfferTextField(
          label: l10n.newOfferPriceLabel,
          hint: l10n.newOfferPriceHint,
          controller: price,
          validator: validPrice,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(9),
          ],
        ),
        gap,
        if (service)
          const OfferServiceFields()
        else ...[
          OfferVariantsField(kind: kind, controller: sizes),
          gap,
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            decoration: BoxDecoration(
              color: PsBrand.fieldFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: PsBrand.fieldBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.newOfferStockTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        l10n.newOfferStockHint,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: PsBrand.fieldHint,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: trackStock,
                  onChanged: onTrackStock,
                  activeTrackColor: PsBrand.violet,
                ),
              ],
            ),
          ),
          if (trackStock) ...[
            gap,
            OfferTextField(
              label: l10n.newOfferStockQuantityLabel,
              hint: '10',
              controller: stock,
              validator: validStock,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
            ),
          ],
        ],
        gap,
        OfferPhotosField(
          photos: photos,
          onAdd: onAddPhoto,
          onRemove: onRemovePhoto,
          showError: photoError,
        ),
      ],
    );
  }
}
