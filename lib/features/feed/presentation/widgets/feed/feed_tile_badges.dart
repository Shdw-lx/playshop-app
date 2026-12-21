import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _white = PsColors.textPrimary;

/// Pastille « ▶ 0:18 » d'une carte vidéo (la durée vient du serveur).
class VideoDurationBadge extends StatelessWidget {
  const VideoDurationBadge(this.duration, {super.key});
  final Duration? duration;

  String _fmt(Duration d) =>
      '${d.inSeconds ~/ 60}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final d = duration;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PsColors.surfaceGlass,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PsColors.white10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            const Icon(Icons.play_arrow_rounded, size: 16, color: _white),
            if (d != null)
              Text(
                _fmt(d),
                style: PsText.caption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Badge « Nouveau » (maquette V2).
class NewBadge extends StatelessWidget {
  const NewBadge({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: PsColors.accent30,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: PsColors.white10),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        AppLocalizations.of(context).feedNewBadge,
        style: PsText.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _white,
        ),
      ),
    ),
  );
}
