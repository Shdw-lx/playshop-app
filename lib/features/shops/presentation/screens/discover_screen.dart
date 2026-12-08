import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_filters.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_results.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_search_field.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';

/// Maquette V03 : recherche, filtres et offres.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;

    return PsBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          // Le bas est géré à la main : la liste défile sous la barre flottante.
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: DiscoverSearchField(),
                    ),
                  ),
                  const SliverToBoxAdapter(child: DiscoverFilters()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.discoverOffersTitle,
                          style: PsText.section.copyWith(
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const DiscoverResults(),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: MediaQuery.paddingOf(context).bottom + 8,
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
