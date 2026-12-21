import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/new_offer_no_shop.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/new_offer_save_bar.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/new_offer_top_bar.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_form_fields.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_photos_field.dart';
import 'package:playshop_app/features/feed/data/upload_queue.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/shared/utils/pick_post_image.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/shared/utils/navigation.dart';

/// Maquette 59 : création d'un produit dans la boutique de l'utilisateur.
class NewOfferScreen extends ConsumerStatefulWidget {
  const NewOfferScreen({super.key});

  @override
  ConsumerState<NewOfferScreen> createState() => _NewOfferScreenState();
}

class _NewOfferScreenState extends ConsumerState<NewOfferScreen> {
  static const _maxImageBytes = 5 * 1024 * 1024; // limite du serveur

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _category = TextEditingController();
  final _price = TextEditingController();
  final _sizes = TextEditingController();
  final _stock = TextEditingController();
  final List<Uint8List> _photos = [];
  OfferKind _kind = OfferKind.product;
  bool _trackStock = false;
  bool _photoError = false;

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _price.dispose();
    _sizes.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    final l10n = AppLocalizations.of(context);
    if (_photos.length >= OfferPhotosField.maxPhotos) return;
    try {
      final bytes = await pickPostImage();
      if (bytes == null || !mounted) return;
      if (bytes.lengthInBytes > _maxImageBytes) {
        PsToast.error(context, l10n.errorImageTooLarge);
        return;
      }
      setState(() {
        _photos.add(bytes);
        _photoError = false;
      });
    } catch (_) {
      if (mounted) PsToast.error(context, l10n.createPostPhotoError);
    }
  }

  void _save() {
    final valid = _formKey.currentState!.validate();
    setState(() => _photoError = _photos.isEmpty);
    if (!valid || _photos.isEmpty) return;

    // TODO : proposer le choix de la boutique quand il y en a plusieurs.
    final shops = ref.read(myShopsProvider).value;
    if (shops == null || shops.isEmpty) return;

    ref
        .read(uploadQueueProvider.notifier)
        .enqueueOffer(
          OfferDraft(
            shopId: shops.first.id,
            kind: _kind,
            name: _name.text,
            category: _category.text,
            price: int.parse(_price.text.trim()),
            sizes: _kind != OfferKind.service
                ? [
                    for (final s in _sizes.text.split(','))
                      if (s.trim().isNotEmpty) s.trim(),
                  ]
                : const [],
            trackStock: _kind != OfferKind.service && _trackStock,
            stockQuantity: _kind != OfferKind.service && _trackStock
                ? int.tryParse(_stock.text.trim())
                : null,
            photos: List.of(_photos),
          ),
        );
    context.go(AppRoutes.feed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shops = ref.watch(myShopsProvider);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  NewOfferTopBar(
                    title: l10n.newOfferTitle,
                    onBack: () => closeOrGo(context, AppRoutes.feed),
                  ),
                  Expanded(
                    child: shops.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => Center(
                        child: Text(
                          l10n.feedErrorTitle,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      data: (list) =>
                          list.isEmpty ? const NewOfferNoShop() : _form(l10n),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _form(AppLocalizations l10n) {
    return Column(
      children: [
        Expanded(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                OfferFormFields(
                  name: _name,
                  category: _category,
                  price: _price,
                  sizes: _sizes,
                  stock: _stock,
                  kind: _kind,
                  onKind: (k) => setState(() => _kind = k),
                  trackStock: _trackStock,
                  onTrackStock: (v) => setState(() => _trackStock = v),
                  photos: _photos,
                  onAddPhoto: _addPhoto,
                  onRemovePhoto: (i) => setState(() => _photos.removeAt(i)),
                  photoError: _photoError,
                ),
              ],
            ),
          ),
        ),
        NewOfferSaveBar(
          label: l10n.newOfferSave,
          busy: false,
          onPressed: _save,
        ),
      ],
    );
  }
}
