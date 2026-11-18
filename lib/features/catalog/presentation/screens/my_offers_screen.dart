import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/catalog/catalog_offer_row.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/catalog/catalog_parts.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/catalog/offer_status_sheet.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_filter_chip.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/shared/widgets/ps_confirm_dialog.dart';

/// Maquette 58 : gestion du catalogue (Produits / Services).
class MyOffersScreen extends ConsumerStatefulWidget {
  const MyOffersScreen({super.key});

  @override
  ConsumerState<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends ConsumerState<MyOffersScreen> {
  bool? _services; // null = choisi automatiquement

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  void _add() => context.push(AppRoutes.newOffer);

  Future<void> _setStatus(Offer offer, OfferStatus status) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(offerRepositoryProvider).setStatus(offer.id, status);
      ref.invalidate(myOffersProvider);
      ref.invalidate(offersProvider);
    } catch (_) {
      if (!mounted) return;
      PsToast.error(context, l10n.newOfferError);
    }
  }

  Future<void> _delete(Offer offer) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmDestructive(
      context,
      title: l10n.offerDeleteConfirm,
      confirmLabel: l10n.postDelete,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(deleteOfferProvider)(offer.id);
      if (!mounted) return;
      PsToast.success(context, l10n.offerDeleted);
    } catch (_) {
      if (!mounted) return;
      PsToast.error(context, l10n.newOfferError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offers = ref.watch(myOffersProvider);
    // Sans choix de l'utilisateur : onglet Services si on n'a que des services.
    final all = offers.value ?? const <Offer>[];
    final services =
        _services ??
        (all.isNotEmpty && all.every((o) => o.kind == OfferKind.service));

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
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
                          onPressed: _close,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.catalogTitle,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        CatalogAddButton(onTap: _add),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: [
                        PsFilterChip(
                          label: l10n.offerKindProducts,
                          selected: !services,
                          onTap: () => setState(() => _services = false),
                        ),
                        PsFilterChip(
                          label: l10n.offerKindServices,
                          selected: services,
                          onTap: () => setState(() => _services = true),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: offers.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => Center(
                        child: Text(
                          l10n.feedErrorTitle,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      data: (items) {
                        // La gastronomie est rangée avec les produits.
                        final list = [
                          for (final o in items)
                            if ((o.kind == OfferKind.service) == services) o,
                        ];
                        if (list.isEmpty) {
                          return SingleChildScrollView(
                            child: CatalogEmpty(
                              services: services,
                              onAdd: _add,
                            ),
                          );
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: list.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) => CatalogOfferRow(
                            key: ValueKey(list[i].id),
                            offer: list[i],
                            onTap: () => showOfferStatusSheet(
                              context,
                              offer: list[i],
                              onStatus: (s) => _setStatus(list[i], s),
                              onDelete: () => _delete(list[i]),
                              onOpen: () =>
                                  context.push(AppRoutes.offerPath(list[i].id)),
                            ),
                          ),
                        );
                      },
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
