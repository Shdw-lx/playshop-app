import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/shops/data/shop_draft_store.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/presentation/shop_errors.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_form.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_layout.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_steps.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/shop_place_step.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Créer une boutique, en 3 étapes : type, présentation, lieu.
/// Le brouillon est gardé sur l'appareil jusqu'à la création.
class CreateShopScreen extends ConsumerStatefulWidget {
  const CreateShopScreen({super.key});

  @override
  ConsumerState<CreateShopScreen> createState() => _CreateShopScreenState();
}

class _CreateShopScreenState extends ConsumerState<CreateShopScreen> {
  static const _steps = 3;

  final _form = CreateShopForm();
  bool _forward = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(shopDraftStoreProvider).read();
    if (draft != null) _form.restore(draft, _steps);
    _form.addListener(_save);
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _save() => ref.read(shopDraftStoreProvider).write(_form.toJson());

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = step > _form.step;
      _form.step = step;
      _error = null;
    });
    _save();
  }

  void _back() {
    if (_saving) return;
    if (_form.step > 0) {
      _goTo(_form.step - 1);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  bool _detailsAreValid() {
    final valid = _form.detailsKey.currentState?.validate() ?? false;
    if (_form.category == null) {
      setState(
        () => _error = AppLocalizations.of(context).shopCategoryRequired,
      );
      return false;
    }
    return valid;
  }

  Future<void> _next() async {
    if (_saving) return;
    if (_form.step == 1 && !_detailsAreValid()) return;
    if (_form.step == _steps - 1) {
      await _submit();
    } else {
      _goTo(_form.step + 1);
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!(_form.placeKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final shop = await ref
          .read(shopRepositoryProvider)
          .create(_form.toDraft());
      await ref.read(shopDraftStoreProvider).clear();
      ref.invalidate(myShopsProvider);
      if (!mounted) return;
      PsToast.success(context, l10n.createShopDone);
      // Le profil dessous, la vitrine dessus : le retour revient au profil.
      final router = GoRouter.of(context);
      router
        ..go(AppRoutes.profile)
        ..push(AppRoutes.shopPath(shop.id));
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = shopErrorMessage(e, l10n));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _stepView() => switch (_form.step) {
    0 => ShopKindStep(
      selected: _form.kind,
      onChanged: (k) {
        setState(() => _form.kind = k);
        _save();
      },
    ),
    1 => ShopDetailsStep(
      formKey: _form.detailsKey,
      name: _form.name,
      description: _form.description,
      category: _form.category,
      onCategory: (c) {
        setState(() => _form.category = c);
        _save();
      },
      enabled: !_saving,
    ),
    _ => ShopPlaceStep(
      formKey: _form.placeKey,
      city: _form.city,
      area: _form.area,
      country: _form.country,
      enabled: !_saving,
      onCountry: (code) {
        _form.countryCode = code;
        _save();
      },
    ),
  };

  @override
  Widget build(BuildContext context) {
    return CreateShopLayout(
      step: _form.step,
      steps: _steps,
      forward: _forward,
      saving: _saving,
      error: _error,
      onBack: _back,
      onNext: _next,
      child: _stepView(),
    );
  }
}
