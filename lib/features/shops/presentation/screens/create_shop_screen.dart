import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_header.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_steps.dart';
import 'package:playshop_app/shared/widgets/ps_auth_background.dart';

/// Créer une boutique, en 3 étapes : type, présentation, lieu.
class CreateShopScreen extends ConsumerStatefulWidget {
  const CreateShopScreen({super.key});

  @override
  ConsumerState<CreateShopScreen> createState() => _CreateShopScreenState();
}

class _CreateShopScreenState extends ConsumerState<CreateShopScreen> {
  static const _steps = 3;

  final _detailsForm = GlobalKey<FormState>();
  final _placeForm = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _city = TextEditingController();
  final _area = TextEditingController();
  final _country = TextEditingController();

  int _step = 0;
  bool _forward = true;
  bool _saving = false;
  String? _error;
  ShopKind _kind = ShopKind.mixed;
  ShopCategory? _category;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _city.dispose();
    _area.dispose();
    _country.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = step > _step;
      _step = step;
      _error = null;
    });
  }

  void _back() {
    if (_saving) return;
    if (_step > 0) {
      _goTo(_step - 1);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  Future<void> _next() async {
    if (_saving) return;
    if (_step == 1 && !(_detailsForm.currentState?.validate() ?? false)) return;
    if (_step == _steps - 1) {
      await _submit();
    } else {
      _goTo(_step + 1);
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!(_placeForm.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final shop = await ref
          .read(shopRepositoryProvider)
          .create(
            ShopDraft(
              kind: _kind,
              name: _name.text,
              city: _city.text,
              category: _category,
              description: _description.text,
              area: _area.text,
              country: _country.text,
            ),
          );
      ref.invalidate(myShopsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.createShopDone)));
      // Le profil dessous, la vitrine dessus : le retour revient au profil.
      final router = GoRouter.of(context);
      router
        ..go(AppRoutes.profile)
        ..push(AppRoutes.shopPath(shop.id));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.authErrorGeneric);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _stepView() => switch (_step) {
    0 => ShopKindStep(
      selected: _kind,
      onChanged: (k) => setState(() => _kind = k),
    ),
    1 => ShopDetailsStep(
      formKey: _detailsForm,
      name: _name,
      description: _description,
      category: _category,
      onCategory: (c) => setState(() => _category = c),
      enabled: !_saving,
    ),
    _ => ShopPlaceStep(
      formKey: _placeForm,
      city: _city,
      area: _area,
      country: _country,
      enabled: !_saving,
      onSubmit: _next,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final last = _step == _steps - 1;

    return PopScope(
      canPop: _step == 0 && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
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
                      title: l10n.createShopTitle,
                      backLabel: l10n.actionGoBack,
                      onBack: _back,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: CreateShopStepper(
                        step: _step,
                        total: _steps,
                        label: l10n.createShopStep(_step + 1, _steps),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        child: AnimatedSwitcher(
                          duration: reduce ? Duration.zero : PsDurations.screen,
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: Offset(_forward ? .06 : -.06, 0),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          ),
                          child: KeyedSubtree(
                            key: ValueKey(_step),
                            child: _stepView(),
                          ),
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
                            label: last
                                ? l10n.createShopSubmit
                                : l10n.actionContinue,
                            onPressed: _next,
                            loading: _saving,
                            showArrow: !last,
                          ),
                        ],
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
