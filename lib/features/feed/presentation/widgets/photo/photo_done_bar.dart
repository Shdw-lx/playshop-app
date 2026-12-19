import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';

const _glass = Color(0x8C1A1A22);
const _line = Color(0x1AFFFFFF);
const _white = Color(0xFFF8FAFC);
const _violet = Color(0xFF7C3AED);
const _blue = Color(0xFF3B82F6);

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
