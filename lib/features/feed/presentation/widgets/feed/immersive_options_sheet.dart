import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';

const _glass = PsColors.surfaceGlass; // rgba(26,26,34,.55)
const _line = PsColors.white10; // blanc .10
const _muted = PsColors.textSecondary;

/// Options d'un contenu en mode immersif (maquette H4). « Supprimer » n'est
/// proposé qu'à son propriétaire ; les autres actions, qu'aux autres.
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
    return _OptionRow(
      icon: icon,
      title: title,
      body: body,
      danger: danger,
      onTap: () {
        Navigator.of(ctx).pop();
        (onTap ?? () => showComingSoon(context))();
      },
    );
  }

  return showPsSheet<void>(
    context,
    builder: (ctx) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.immersiveOptions,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: PsColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 5),
          item(
            ctx,
            icon: Icons.star_border_rounded,
            title: l10n.immersiveWhy,
            body: l10n.immersiveWhyBody,
          ),
          if (!mine) ...[
            item(
              ctx,
              icon: Icons.favorite_border_rounded,
              title: l10n.immersiveNotInterested,
              body: l10n.immersiveNotInterestedBody,
            ),
            item(
              ctx,
              icon: Icons.person_outline_rounded,
              title: l10n.immersiveMuteAccount,
            ),
            item(
              ctx,
              icon: Icons.notifications_none_rounded,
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
  );
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.body,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? body;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = danger ? PsBrand.error : PsColors.textPrimary;
    return Semantics(
      button: true,
      child: Material(
        color: _glass,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: _line),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                spacing: 12,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x12FFFFFF), // blanc .07
                    ),
                    child: Icon(icon, size: 24, color: tone),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 18 / 14,
                            color: tone,
                          ),
                        ),
                        if (body != null)
                          Text(
                            body!,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 16 / 12,
                              color: _muted,
                            ),
                          ),
                      ],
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
