import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Affiché quand l'utilisateur n'a pas encore de boutique.
class NewOfferNoShop extends StatelessWidget {
  const NewOfferNoShop({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 0),
      child: Column(
        children: [
          const PsIcon(PsIconName.store, size: 56),
          const SizedBox(height: 16),
          Text(
            l10n.newOfferNoShopTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.newOfferNoShopBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.4,
              color: PsBrand.bodyText,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 240,
            child: PsGradientButton(
              label: l10n.newOfferNoShopCta,
              onPressed: () => context.push(AppRoutes.createShop),
              expanded: true,
              gradient: PsBrand.vivid,
              pill: true,
            ),
          ),
        ],
      ),
    );
  }
}
