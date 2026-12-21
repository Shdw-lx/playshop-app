import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// « ♪ titre · artiste », sous la légende d'une publication.
class ImmersiveSoundPill extends StatelessWidget {
  const ImmersiveSoundPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: PsColors.surfaceGlassStrong,
        border: Border.all(color: PsColors.white14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.music_note_rounded, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
