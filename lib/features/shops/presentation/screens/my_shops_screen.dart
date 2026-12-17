import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/presentation/widgets/my_shops/my_shop_card.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';
import 'package:playshop_app/shared/widgets/ps_button.dart';
import 'package:playshop_app/shared/widgets/ps_round_button.dart';

/// « Mes boutiques » (maquette 54) : toucher une carte ouvre la vitrine.
class MyShopsScreen extends ConsumerWidget {
  const MyShopsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;

    return PsBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                PsRoundButton(
                  icon: Icons.chevron_left_rounded,
                  label: l10n.actionGoBack,
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go(AppRoutes.profile),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.myShopsTitle,
                    style: PsText.title.copyWith(color: p.textPrimary),
                  ),
                ),
                Expanded(
                  child: ref
                      .watch(myShopsProvider)
                      .when(
                        loading: () => Center(
                          child: CircularProgressIndicator(color: p.accent),
                        ),
                        error: (_, _) => Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 16,
                            children: [
                              Text(
                                l10n.authErrorGeneric,
                                style: PsText.body.copyWith(
                                  color: p.textSecondary,
                                ),
                              ),
                              SizedBox(
                                width: 200,
                                child: PsButton(
                                  label: l10n.actionRetry,
                                  onPressed: () =>
                                      ref.invalidate(myShopsProvider),
                                ),
                              ),
                            ],
                          ),
                        ),
                        data: (shops) => ListView.separated(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: shops.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, i) => MyShopCard(
                            shop: shops[i],
                            onTap: () =>
                                context.push(AppRoutes.shopPath(shops[i].id)),
                          ),
                        ),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
