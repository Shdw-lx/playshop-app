import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

class FeedHeader extends StatelessWidget {
  const FeedHeader({super.key, this.showName = true});

  final bool showName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
      child: Row(
        children: [
          Semantics(
            label: showName ? null : l10n.appName,
            header: !showName,
            child: const PsIcon(PsIconName.playshopMark, size: 30),
          ),
          if (showName) ...[
            const SizedBox(width: 10),
            Semantics(
              header: true,
              child: Text(
                l10n.appName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
          const Spacer(),
          _HeaderAction(
            icon: PsIconName.search,
            label: l10n.feedSearch,
            onTap: () => context.go(AppRoutes.shops),
          ),
          _HeaderAction(
            icon: PsIconName.notifications,
            label: l10n.feedNotifications,
            onTap: () => showComingSoon(context),
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final PsIconName icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(child: PsIcon(icon, size: 24, outlined: true)),
        ),
      ),
    );
  }
}
