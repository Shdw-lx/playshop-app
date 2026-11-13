import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_filters.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_results.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_search_field.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Maquette 10 : recherche, filtres et offres.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.navDiscover,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const DiscoverSearchField(),
                        ],
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: DiscoverFilters()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.discoverOffersTitle,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const DiscoverResults(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
