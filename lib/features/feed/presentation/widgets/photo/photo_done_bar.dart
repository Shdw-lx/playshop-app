import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;
const _white = PsColors.textPrimary;
const _violet = PsColors.accent;
const _blue = PsColors.accentBlue;

/// Bouton « Terminé » dans sa pilule en verre.
class PhotoDoneBar extends StatelessWidget {
  const PhotoDoneBar({super.key, required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    height: 68,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: _glass,
      borderRadius: BorderRadius.circular(34),
      border: Border.all(color: _line),
    ),
    child: Material(
      clipBehavior: Clip.antiAlias,
      shape: const StadiumBorder(),
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [_violet, _blue]),
        ),
        child: InkWell(
          onTap: busy ? null : onPressed,
          child: Center(
            child: busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _white,
                    ),
                  )
                : Text(
                    AppLocalizations.of(context).photoDone,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _white,
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}
