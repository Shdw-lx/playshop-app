import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';

/// En-tête de conversation (maquette 17).
/// [status] : « En ligne », « Vu à 14:02 »… à brancher quand le serveur l'envoie.
class ChatHeader extends StatelessWidget {
  const ChatHeader({super.key, required this.peer, this.onBack, this.status});

  final Peer? peer;
  final VoidCallback? onBack;
  final String? status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = peer;
    final shop = p?.kind == PeerKind.shop;
    final username = p?.username;
    final canOpen = p != null && (shop || (username?.isNotEmpty ?? false));
    final line =
        status ?? ((username?.isNotEmpty ?? false) ? '@$username' : null);

    void open() {
      if (p == null) return;
      context.push(
        shop
            ? AppRoutes.shopPath(p.shopId ?? p.id)
            : AppRoutes.publicProfilePath(username!, userId: p.id),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 12, 10),
          child: Row(
            spacing: 8,
            children: [
              if (onBack != null)
                IconButton(
                  tooltip: l10n.actionGoBack,
                  onPressed: onBack,
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                  ),
                ),
              FeedAvatar(name: p?.name ?? '', url: p?.avatarUrl, size: 50),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        p?.name ?? '…',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (line != null)
                      Text(
                        line,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: PsBrand.bodyText,
                        ),
                      ),
                  ],
                ),
              ),
              _RoundAction(
                icon: Icons.call_outlined,
                label: l10n.chatCall,
                onTap: () => showComingSoon(context),
              ),
              _RoundAction(
                icon: Icons.videocam_outlined,
                label: l10n.chatVideoCall,
                onTap: () => showComingSoon(context),
              ),
            ],
          ),
        ),
        if (canOpen)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: _ProfilePill(
              icon: shop ? Icons.storefront_outlined : Icons.person_outline,
              label: shop ? l10n.chatViewShop : l10n.chatViewProfile,
              onTap: open,
            ),
          ),
      ],
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: PsBrand.fieldFill,
            border: Border.all(color: PsBrand.fieldBorder),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }
}

class _ProfilePill extends StatelessWidget {
  const _ProfilePill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: PsBrand.fieldFill,
            borderRadius: radius,
            border: Border.all(color: PsBrand.fieldBorder),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Row(
                spacing: 10,
                children: [
                  Icon(icon, size: 20, color: const Color(0xFF9B7CFF)),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF9B7CFF),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: PsBrand.bodyText,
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
