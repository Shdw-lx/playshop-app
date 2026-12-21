import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/profile/domain/profile_repository.dart';
import 'package:playshop_app/features/profile/presentation/widgets/statuses/status_glow_card.dart';
import 'package:playshop_app/features/profile/presentation/widgets/statuses/status_labels.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Carte d'un statut : icône, nom, description et état.
class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.role,
    required this.active,
    required this.actionLabel,
    required this.onTap,
  });

  final ProfileRole role;
  final bool active;

  /// Texte de la pastille quand le statut n'est pas actif (« Bientôt », « Créer »).
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = role.title(l10n);

    return Semantics(
      button: true,
      selected: active,
      label: '$title, ${active ? l10n.statusActive : actionLabel}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: StatusGlowCard(
          active: active,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: PsBrand.violet.withValues(alpha: active ? .28 : .14),
                  border: Border.all(
                    color: active
                        ? PsBrand.fieldBorderFocus
                        : PsBrand.fieldBorder,
                  ),
                ),
                child: Center(
                  child: PsIcon(role.iconName, size: 30, outlined: !active),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      role.description(l10n),
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.35,
                        color: PsBrand.bodyText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _StateChip(active: active, label: actionLabel),
            ],
          ),
        ),
      ),
    );
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({required this.active, required this.label});
  final bool active;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: active ? PsBrand.vivid : null,
        border: active ? null : Border.all(color: PsBrand.fieldBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (active) ...[
            const Icon(Icons.check_rounded, size: 14, color: Colors.white),
            const SizedBox(width: 3),
          ],
          Text(
            active ? l10n.statusActive : label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : PsBrand.fieldHint,
            ),
          ),
        ],
      ),
    );
  }
}
