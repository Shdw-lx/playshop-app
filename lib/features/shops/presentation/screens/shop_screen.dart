import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_actions.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_draft_card.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_header.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_identity.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_offers_tab.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_posts_tab.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_stats.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_status_banner.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_tab_bodies.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_tabs.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';
import 'package:playshop_app/shared/widgets/ps_button.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Vitrine d'une boutique (maquettes 1.4 et V04).
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key, required this.shopId});
  final String shopId;

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  int _tab = 0;

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.feed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(shopProvider(widget.shopId));
    return PsBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: async.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: context.ps.accent),
          ),
          error: (_, _) => _Message(
            text: l10n.authErrorGeneric,
            action: l10n.actionRetry,
            onAction: () => ref.invalidate(shopProvider(widget.shopId)),
          ),
          data: (shop) => shop == null
              ? _Message(
                  text: l10n.shopNotFound,
                  action: l10n.actionGoBack,
                  onAction: _goBack,
                )
              : _content(shop),
        ),
      ),
    );
  }

  Widget _content(Shop shop) {
    final l10n = AppLocalizations.of(context);
    final tabs = tabsFor(shop.kind);
    final index = _tab.clamp(0, tabs.length - 1);

    final body = switch (tabs[index]) {
      ShopTab.products => ShopOffersTab(shopId: shop.id, services: false),
      ShopTab.services => ShopOffersTab(shopId: shop.id, services: true),
      ShopTab.posts => ShopPostsTab(shopId: shop.id),
      ShopTab.reviews => ShopEmptyTab(
        icon: PsIconName.star,
        message: l10n.shopEmptyReviews,
      ),
      ShopTab.about => ShopAboutTab(shop: shop),
    };
    final offerCount = ref
        .watch(shopOffersProvider(shop.id))
        .value
        ?.where(isShownInShop)
        .length;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ShopHeader(
            shop: shop,
            onBack: _goBack,
            onEdit: shop.isEditable
                ? () => context.push(AppRoutes.editShopPath(shop.id))
                : null,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          sliver: SliverList.list(
            children: [
              ShopIdentity(shop: shop),
              const SizedBox(height: 14),
              ShopStats(shop: shop, offers: offerCount),
              if (!shop.isMine) ...[
                const SizedBox(height: 14),
                ShopActions(shop: shop),
              ],
              if (shop.isMine && shop.status == ShopStatus.draft) ...[
                const SizedBox(height: 14),
                ShopDraftCard(shop: shop),
              ] else if (shop.isMine && shop.status != ShopStatus.active) ...[
                const SizedBox(height: 14),
                ShopStatusBanner(status: shop.status),
              ],
              const SizedBox(height: 16),
              ShopTabBar(
                tabs: tabs,
                selected: index,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AnimatedSwitcher(
              duration: PsDurations.panel,
              child: KeyedSubtree(key: ValueKey(tabs[index]), child: body),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    required this.action,
    required this.onAction,
  });
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const PsIcon(PsIconName.store, size: 56, outlined: true),
            Text(
              text,
              textAlign: TextAlign.center,
              style: PsText.body.copyWith(color: context.ps.textSecondary),
            ),
            SizedBox(
              width: 200,
              child: PsButton(label: action, onPressed: onAction),
            ),
          ],
        ),
      ),
    );
  }
}
