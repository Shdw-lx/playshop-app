import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/sign_in_gate.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/presentation/open_conversation.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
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
          child: Material(
            color: Colors.transparent,
            child: Ink(
              height: 46,
              decoration: BoxDecoration(
                gradient: PsBrand.vivid,
                borderRadius: BorderRadius.circular(999),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: follow,
                child: Center(
                  child: Text(
                    l10n.shopActionFollow,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 46,
            child: OutlinedButton(
              onPressed: () => openConversation(
                context,
                ref,
                kind: PeerKind.shop,
                id: shop.id,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: PsBrand.fieldBorder),
                shape: const StadiumBorder(),
              ),
              child: Text(
                l10n.shopActionMessage,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
