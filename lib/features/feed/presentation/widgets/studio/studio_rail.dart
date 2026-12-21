import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/sounds/data/sound_providers.dart';
import 'package:playshop_app/shared/widgets/ps_round_button.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;

/// Retour, son choisi (s'il y en a un) et « Couverture » (maquette S3).
class StudioTopBar extends ConsumerWidget {
  const StudioTopBar({
    super.key,
    required this.onBack,
    required this.onSound,
    required this.onCover,
  });

  final VoidCallback onBack;
  final VoidCallback onSound;
  final VoidCallback onCover;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sound = ref.watch(selectedSoundProvider);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        spacing: 8,
        children: [
          PsRoundButton(
            icon: Icons.chevron_left_rounded,
            label: l10n.actionGoBack,
            onPressed: onBack,
          ),
          Expanded(
            child: Center(
              child: sound == null
                  ? const SizedBox.shrink()
                  : _Chip(label: '♪ ${sound.label}', onTap: onSound),
            ),
          ),
          _Chip(label: l10n.studioCover, onTap: onCover, wide: true),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap, this.wide = false});

  final String label;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: _glass,
      clipBehavior: Clip.antiAlias,
      shape: const StadiumBorder(side: BorderSide(color: _line)),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: wide ? 44 : 36,
          width: wide ? 134 : null,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: PsColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Texte, Voix, Son, Filtres, Vitesse : tuiles de verre à droite (S3).
class StudioRail extends StatelessWidget {
  const StudioRail({
    super.key,
    required this.onText,
    required this.onVoice,
    required this.onSound,
    required this.onFilter,
    required this.onSpeed,
  });

  final VoidCallback onText;
  final VoidCallback onVoice;
  final VoidCallback onSound;
  final VoidCallback onFilter;
  final VoidCallback onSpeed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        _Tool(Icons.title_rounded, l10n.studioText, onText),
        _Tool(Icons.mic_none_rounded, l10n.studioVoice, onVoice),
        _Tool(Icons.music_note_outlined, l10n.studioSoundTool, onSound),
        _Tool(Icons.filter_alt_outlined, l10n.studioFilters, onFilter),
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
    child: Material(
      color: _glass,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _line),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 60,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Icon(icon, color: PsColors.textPrimary, size: 24),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: PsColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
