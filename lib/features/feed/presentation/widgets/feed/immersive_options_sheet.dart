import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';

/// Options d'un contenu en mode immersif (maquette 32). « Supprimer » n'est
/// proposé qu'à son propriétaire ; les actions de signalement, qu'aux autres.
Future<void> showImmersiveOptions(
  BuildContext context, {
  required bool mine,
  required VoidCallback onDelete,
}) {
  final l10n = AppLocalizations.of(context);

  Widget item(
    BuildContext ctx, {
    required IconData icon,
    required String title,
    String? body,
    VoidCallback? onTap,
    bool danger = false,
  }) {
    final color = danger ? PsBrand.error : Colors.white;
    return ListTile(
      leading: Icon(icon, color: danger ? PsBrand.error : PsBrand.link),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w700, color: color),
      ),
      subtitle: body == null
          ? null
          : Text(body, style: const TextStyle(color: PsBrand.bodyText)),
      onTap: () {
        Navigator.of(ctx).pop();
        (onTap ?? () => showComingSoon(context))();
      },
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.immersiveOptions,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            item(
              ctx,
              icon: Icons.info_outline_rounded,
              title: l10n.immersiveWhy,
              body: l10n.immersiveWhyBody,
            ),
            if (!mine) ...[
              item(
                ctx,
                icon: Icons.thumb_down_alt_outlined,
                title: l10n.immersiveNotInterested,
                body: l10n.immersiveNotInterestedBody,
              ),
              item(
                ctx,
                icon: Icons.person_off_outlined,
                title: l10n.immersiveMuteAccount,
              ),
              item(
                ctx,
                icon: Icons.flag_outlined,
                title: l10n.immersiveReport,
                body: l10n.immersiveReportBody,
                danger: true,
              ),
            ],
            if (mine)
              item(
                ctx,
                icon: Icons.delete_outline_rounded,
                title: l10n.postDelete,
                onTap: onDelete,
                danger: true,
              ),
          ],
        ),
      ),
    ),
  );
}
