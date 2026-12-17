import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_button.dart';

/// Invitation du visiteur à se connecter (maquette F1).
class FeedVisitorBanner extends StatelessWidget {
  const FeedVisitorBanner({super.key});

  String _go(String path) =>
      Uri(path: path, queryParameters: {'from': AppRoutes.feed}).toString();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PsGlass.fill,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: PsGlass.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            l10n.feedVisitorPrompt,
            style: PsText.secondary.copyWith(
              fontSize: 14,
              color: context.ps.textPrimary,
            ),
          ),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: PsButton(
                  label: l10n.authSignInSubmit,
                  kind: PsButtonKind.secondary,
                  onPressed: () => context.push(_go(AppRoutes.signIn)),
                ),
              ),
              Expanded(
                child: PsButton(
                  label: l10n.feedVisitorCreate,
                  onPressed: () => context.push(_go(AppRoutes.signUp)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
