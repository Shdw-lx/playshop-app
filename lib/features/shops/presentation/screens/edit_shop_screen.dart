import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/shop_errors.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_form.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_header.dart';
import 'package:playshop_app/features/shops/presentation/widgets/edit/edit_shop_body.dart';
import 'package:playshop_app/shared/utils/pick_image.dart';
import 'package:playshop_app/shared/widgets/ps_auth_background.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/shared/utils/navigation.dart';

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
    // Image choisie : on l'annule ; sinon on demande la suppression.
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
    final ok = [
      _form.detailsKey,
      _form.placeKey,
    ].map((k) => k.currentState?.validate() ?? false).toList();
    if (_form.category == null) {
      setState(() => _error = l10n.shopCategoryRequired);
      return;
    }
    if (ok.contains(false)) return;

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
      closeOrGo(context, AppRoutes.shopPath(widget.shopId));
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = shopErrorMessage(e, l10n));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _content(Shop shop) {
    // Préremplit une seule fois, avec les valeurs actuelles.
    if (!_ready) _form.fillFrom(shop, context);
    _ready = true;
    return EditShopBody(
      shop: shop,
      form: _form,
      cover: _cover,
      logo: _logo,
      dropCover: _dropCover,
      dropLogo: _dropLogo,
      saving: _saving,
      error: _error,
      onPickCover: () => _pick(logo: false),
      onPickLogo: () => _pick(logo: true),
      onRemoveCover: () => _remove(logo: false),
      onRemoveLogo: () => _remove(logo: true),
      onCategory: (c) => setState(() => _form.category = c),
      onSave: _save,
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
                      onBack: () => _saving
                          ? null
                          : closeOrGo(
                              context,
                              AppRoutes.shopPath(widget.shopId),
                            ),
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
