import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/interests/data/interests_controller.dart';
import 'package:playshop_app/features/interests/domain/interest.dart';
import 'package:playshop_app/features/interests/presentation/widgets/interest_card.dart';
import 'package:playshop_app/features/interests/presentation/widgets/interests_progress.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/widgets/pane_scope.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Centres d'intérêt (maquette 15). [onboarding] : juste après l'inscription
/// (« Passer » possible, puis le fil) ; sinon, modification depuis Paramètres.
class InterestsPage extends ConsumerStatefulWidget {
  const InterestsPage({super.key, this.onboarding = false});

  final bool onboarding;

  @override
  ConsumerState<InterestsPage> createState() => _InterestsPageState();
}

class _InterestsPageState extends ConsumerState<InterestsPage> {
  late final Set<String> _picked = {
    for (final i in ref.read(interestsProvider)) i.id,
  };
  bool _saving = false;
  bool _touched = false;

  void _toggle(String id) => setState(() {
    _touched = true;
    if (!_picked.remove(id)) _picked.add(id);
  });

  Future<void> _done(List<ShopCategory> all) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final ok = await ref.read(interestsProvider.notifier).save([
      for (final c in all)
        if (_picked.contains(c.id)) Interest(id: c.id, name: c.name),
    ]);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!ok) return PsToast.error(context, l10n.errorNetwork);
    if (!mounted) return;
    setState(() => _saving = false);
    if (widget.onboarding) return context.go(AppRoutes.feed);
    PsToast.success(context, l10n.interestsSaved);
    if (PaneScope.isEmbedded(context)) return;
    context.canPop() ? context.pop() : context.go(AppRoutes.profile);
  }

  Future<void> _skip() async {
    await ref.read(interestsProvider.notifier).markSeen();
    if (mounted) context.go(AppRoutes.feed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(interestsProvider, (_, next) {
      if (_touched) return;
      setState(() {
        _picked
          ..clear()
          ..addAll([for (final i in next) i.id]);
      });
    });
    final categories = ref.watch(shopCategoriesProvider);
    final showBack = !widget.onboarding && !PaneScope.isEmbedded(context);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  SizedBox(
                    height: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          if (showBack)
                            IconButton(
                              tooltip: l10n.actionGoBack,
                              onPressed: () => context.canPop()
                                  ? context.pop()
                                  : context.go(AppRoutes.profile),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                              ),
                            )
                          else
                            const _Brand(),
                          const Spacer(),
                          if (widget.onboarding)
                            TextButton.icon(
                              onPressed: _skip,
                              iconAlignment: IconAlignment.end,
                              icon: const Icon(
                                Icons.chevron_right_rounded,
                                color: PsBrand.link,
                              ),
                              label: Text(
                                l10n.interestsSkip,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: PsBrand.link,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: categories.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          color: PsBrand.fieldBorderFocus,
                        ),
                      ),
                      error: (_, _) => Center(
                        child: TextButton(
                          onPressed: () =>
                              ref.invalidate(shopCategoriesProvider),
                          child: Text(l10n.actionRetry),
                        ),
                      ),
                      data: _content,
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

  Widget _content(List<ShopCategory> all) {
    final l10n = AppLocalizations.of(context);
    final count = _picked.length;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                _Headline(
                  first: l10n.interestsHeadline1,
                  second: l10n.interestsHeadline2,
                ),
                Text(
                  l10n.interestsBody(minInterests),
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: PsBrand.bodyText,
                  ),
                ),
                Container(
                  height: 1.5,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        PsBrand.violet,
                        PsBrand.link,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Row(
                  spacing: 10,
                  children: [
                    Container(width: 4, height: 22, color: PsBrand.violet),
                    Text(
                      l10n.interestsExplore,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                // Deux par ligne ; la dernière, seule, est centrée.
                LayoutBuilder(
                  builder: (_, box) {
                    final w = ((box.maxWidth - 14) / 2).floorToDouble();
                    return Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        for (var i = 0; i < all.length; i++)
                          SizedBox(
                            width: w,
                            child: InterestCard(
                              category: all[i],
                              index: i,
                              selected: _picked.contains(all[i].id),
                              onTap: () => _toggle(all[i].id),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                InterestsProgress(count: count, min: minInterests),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: PsGradientButton(
            label: widget.onboarding ? l10n.actionContinue : l10n.editSave,
            onPressed: count >= minInterests && !_saving
                ? () => _done(all)
                : null,
            expanded: true,
            gradient: PsBrand.vivid,
            pill: true,
            trailingIcon: widget.onboarding
                ? Icons.arrow_forward_rounded
                : null,
          ),
        ),
      ],
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        const PsIcon(PsIconName.playshopMark, size: 34),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Play',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            ShaderMask(
              shaderCallback: (r) => PsBrand.vivid.createShader(r),
              child: const Text(
                'Shop',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.first, required this.second});

  final String first;
  final String second;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 34,
      height: 1.1,
      fontWeight: FontWeight.w900,
      color: Colors.white,
    );
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(first, style: style),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Flexible(
                child: ShaderMask(
                  shaderCallback: (r) => PsBrand.vivid.createShader(r),
                  child: Text(second, style: style),
                ),
              ),
              const Text('✨', style: TextStyle(fontSize: 28)),
            ],
          ),
        ],
      ),
    );
  }
}
