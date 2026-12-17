import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/auth/presentation/widgets/sign_in_gate.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/presentation/open_conversation.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/widgets/ps_button.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';

/// « Suivre » et « Message » sur la vitrine d'une boutique (pas la sienne).
class ShopActions extends ConsumerWidget {
  const ShopActions({super.key, required this.shop});

  final Shop shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    Future<void> follow() async {
      if (!await requireSignedIn(context, ref)) return;
      // Pas encore d'API « suivre une boutique » côté serveur.
      if (context.mounted) showComingSoon(context);
    }

    return Row(
      spacing: 10,
      children: [
        Expanded(
          flex: 8,
          child: PsButton(label: l10n.shopActionFollow, onPressed: follow),
        ),
        Expanded(
          flex: 5,
          child: PsButton(
            label: l10n.shopActionMessage,
            kind: PsButtonKind.secondary,
            onPressed: () => openConversation(
              context,
              ref,
              kind: PeerKind.shop,
              id: shop.id,
            ),
          ),
        ),
      ],
    );
  }
}
