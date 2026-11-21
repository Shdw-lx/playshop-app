import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/shop_errors.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_form.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_header.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_steps.dart';
import 'package:playshop_app/features/shops/presentation/widgets/edit/shop_image_slot.dart';
import 'package:playshop_app/shared/utils/country_name.dart';
import 'package:playshop_app/shared/utils/pick_image.dart';
import 'package:playshop_app/shared/widgets/ps_auth_background.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Modifier ma boutique : logo, couverture, présentation, lieu.
class EditShopScreen extends ConsumerStatefulWidget {
  const EditShopScreen({super.key, required this.shopId});
  final String shopId;

  @override
  ConsumerState<EditShopScreen> createState() => _EditShopScreenState();
}

class _EditShopScreenState extends ConsumerState<EditShopScreen> {
  static const _maxImageBytes = 5 * 1024 * 1024; // limite du serveur

  final _form = CreateShopForm();
  bool _ready = false;
  bool _saving = false;
  String? _error;

  // Images choisies (pas encore envoyées) et suppressions demandées.
  Uint8List? _logo;
  Uint8List? _cover;
  bool _dropLogo = false;
  bool _dropCover = false;

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  /// Préremplit une seule fois, avec les valeurs actuelles.
  void _init(Shop shop) {
    if (_ready) return;
    _ready = true;
    _form
      ..name.text = shop.name
      ..description.text = shop.description ?? ''
      ..city.text = shop.city ?? ''
      ..area.text = shop.area ?? ''
      ..category = shop.category;
    // Un ancien pays tapé à la main n'est pas un code : on le fait rechoisir.
    final code = shop.country;
    if (code != null && code.length == 2) {
      _form.countryCode = code.toUpperCase();
      _form.country.text = countryName(context, code);
    }
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.shopPath(widget.shopId));
    }
  }

  Future<void> _pick({required bool logo}) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    try {
      final bytes = await pickProfileImage(
        logo ? ProfileImageKind.avatar : ProfileImageKind.banner,
      );
      if (bytes == null || !mounted) return;
      if (bytes.lengthInBytes > _maxImageBytes) {
        setState(() => _error = l10n.errorImageTooLarge);
        return;
      }
      setState(() {
        _error = null;
        if (logo) {
          _logo = bytes;
          _dropLogo = false;
        } else {
          _cover = bytes;
          _dropCover = false;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _error = l10n.authErrorGeneric);
    }
  }

  void _remove({required bool logo}) => setState(() {
    if (logo) {
      _dropLogo = _logo == null;
      _logo = null;
    } else {
      _dropCover = _cover == null;
      _cover = null;
    }
  });

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final detailsOk = _form.detailsKey.currentState?.validate() ?? false;
    final placeOk = _form.placeKey.currentState?.validate() ?? false;
    if (_form.category == null) {
      setState(() => _error = l10n.shopCategoryRequired);
      return;
    }
    if (!detailsOk || !placeOk) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(shopRepositoryProvider);
      final id = widget.shopId;
      await repo.update(id, _form.toDraft());
      if (_dropLogo) await repo.deleteLogo(id);
      if (_logo != null) await repo.uploadLogo(id, _logo!);
      if (_dropCover) await repo.deleteCover(id);
      if (_cover != null) await repo.uploadCover(id, _cover!);
      ref
        ..invalidate(myShopsProvider)
        ..invalidate(shopProvider(id));
      if (!mounted) return;
      PsToast.success(context, l10n.shopSaved);
      _close();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = shopErrorMessage(e, l10n));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _content(Shop shop) {
    _init(shop);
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
                  bytes: _cover,
                  url: _dropCover ? null : shop.bannerUrl,
                  enabled: !_saving,
                  onPick: () => _pick(logo: false),
                  onRemove: () => _remove(logo: false),
                ),
                const SizedBox(height: 14),
                ShopImageSlot(
                  label: l10n.shopLogoLabel,
                  aspectRatio: 1,
                  width: 120,
                  bytes: _logo,
                  url: _dropLogo ? null : shop.logoUrl,
                  enabled: !_saving,
                  onPick: () => _pick(logo: true),
                  onRemove: () => _remove(logo: true),
                ),
                const SizedBox(height: 24),
                ShopDetailsStep(
                  formKey: _form.detailsKey,
                  name: _form.name,
                  description: _form.description,
                  category: _form.category,
                  onCategory: (c) => setState(() => _form.category = c),
                  enabled: !_saving,
                ),
                const SizedBox(height: 24),
                ShopPlaceStep(
                  formKey: _form.placeKey,
                  city: _form.city,
                  area: _form.area,
                  country: _form.country,
                  enabled: !_saving,
                  onCountry: (code) => _form.countryCode = code,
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
              AuthErrorBanner(message: _error),
              AuthSubmitButton(
                label: l10n.editSave,
                onPressed: _save,
                loading: _saving,
                showArrow: false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shop = ref.watch(shopProvider(widget.shopId));

    Widget message(String text) => Center(
      child: Text(text, style: const TextStyle(color: PsBrand.bodyText)),
    );

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        backgroundColor: PsBrand.welcomeBackgroundMid,
        body: PsAuthBackground(
          wave: false,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    CreateShopTopBar(
                      title: l10n.editShopTitle,
                      backLabel: l10n.actionGoBack,
                      onBack: () {
                        if (!_saving) _close();
                      },
                    ),
                    Expanded(
                      child: shop.when(
                        loading: () => const Center(
                          child: CircularProgressIndicator(
                            color: PsBrand.fieldBorderFocus,
                          ),
                        ),
                        error: (_, _) => message(l10n.authErrorGeneric),
                        data: (s) => s == null || !s.isEditable
                            ? message(l10n.shopNotFound)
                            : _content(s),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
