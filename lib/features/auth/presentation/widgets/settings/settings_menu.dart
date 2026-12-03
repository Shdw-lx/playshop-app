import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/auth/presentation/widgets/settings/settings_card.dart';
import 'package:playshop_app/features/auth/presentation/widgets/settings/settings_sections.dart';

/// La liste des cartes de paramètres. [selected] : section ouverte à droite.
class SettingsMenu extends StatelessWidget {
  const SettingsMenu({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final SettingsSection? selected;
  final ValueChanged<SettingsSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const sections = SettingsSection.values;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: sections.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final s = sections[i];
        return SettingsCard(
          icon: s.icon,
          title: s.title(l10n),
          subtitle: s.subtitle(l10n),
          destructive: s.destructive,
          selected: s == selected,
          onTap: () => onSelect(s),
        );
      },
    );
  }
}
