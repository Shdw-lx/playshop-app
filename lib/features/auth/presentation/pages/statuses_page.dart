import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/statuses/status_card.dart';
import 'package:playshop_app/features/auth/presentation/widgets/statuses/statuses_banner.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/presentation/open_my_shops.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Maquette 13 : les statuts du compte et celui qu'on peut viser.
class StatusesPage extends ConsumerWidget {
  const StatusesPage({super.key});

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).commonComingSoon)),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(myProfileProvider);
    final hasShop = ref.watch(myShopsProvider).value?.isNotEmpty ?? false;

    // Statuts du profil + « Propriétaire » dès qu'une boutique existe.
    final roles = <ProfileRole>{
      ...?profile.value?.roles,
      if (hasShop) ProfileRole.owner,
    };

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                    child: Row(
                      children: [
                        PsBackButton(
                          label: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          circled: true,
                          onPressed: () => _close(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.statusesTitle,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: profile.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            children: [
                              const StatusesBanner(),
                              const SizedBox(height: 18),
                              for (final role in ProfileRole.values) ...[
                                StatusCard(
                                  role: role,
                                  active: roles.contains(role),
                                  actionLabel: role == ProfileRole.owner
                                      ? l10n.statusCreate
                                      : l10n.statusSoon,
                                  onTap: role == ProfileRole.owner
                                      ? () => roles.contains(role)
                                            ? context.push(AppRoutes.myOffers)
                                            : openMyShops(context)
                                      : () => _soon(context),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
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
}
