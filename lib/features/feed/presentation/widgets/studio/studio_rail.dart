import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/sounds/data/sound_providers.dart';

/// Retour et pastille « Ajouter un son ».
class StudioTopBar extends ConsumerWidget {
  const StudioTopBar({super.key, required this.onBack, required this.onSound});

  final VoidCallback onBack;
  final VoidCallback onSound;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sound = ref.watch(selectedSoundProvider);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          PsBackButton(
            label: l10n.actionGoBack,
            circled: true,
            onPressed: onBack,
          ),
          Expanded(
            child: Center(
              child: Material(
                color: Colors.black45,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onSound,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    child: Text(
                      '♪ ${sound?.label ?? l10n.studioAddSound}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}

/// Texte, Voix, Filtres, Vitesse (colonne de droite de la maquette 22).
class StudioRail extends StatelessWidget {
  const StudioRail({
    super.key,
    required this.onText,
    required this.onVoice,
    required this.onFilter,
    required this.onSpeed,
  });

  final VoidCallback onText;
  final VoidCallback onVoice;
  final VoidCallback onFilter;
  final VoidCallback onSpeed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Tool(Icons.text_fields_rounded, l10n.studioText, onText),
        _Tool(Icons.mic_none_rounded, l10n.studioVoice, onVoice),
        _Tool(Icons.auto_awesome_outlined, l10n.studioFilters, onFilter),
        _Tool(Icons.speed_rounded, l10n.studioSpeed, onSpeed),
      ],
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 26),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
