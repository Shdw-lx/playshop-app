import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_bag_illustration.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

/// Bannière du visiteur : invitation à se connecter (maquette 07).
class FeedVisitorBanner extends StatelessWidget {
  const FeedVisitorBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Après la connexion, on revient sur le fil.
    final signIn = Uri(
      path: AppRoutes.signIn,
      queryParameters: {'from': AppRoutes.feed},
    ).toString();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: PsBrand.fieldBorder),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PsBrand.waveDeep, PsBrand.welcomeBackgroundTop],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.feedVisitorTitle,
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.feedVisitorBody,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: PsBrand.bodyText,
                  ),
                ),
                const SizedBox(height: 16),
                PsGradientButton(
                  label: l10n.authSignInSubmit,
                  onPressed: () => context.push(signIn),
                  expanded: false,
                  gradient: PsBrand.vivid,
                  pill: true,
                  trailingIcon: Icons.arrow_forward_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const FeedBagIllustration(size: 110),
        ],
      ),
    );
  }
}
