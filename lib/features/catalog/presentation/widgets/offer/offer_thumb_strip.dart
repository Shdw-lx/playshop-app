import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Bande de miniatures (3 maximum) sous la photo principale.
class OfferThumbStrip extends StatelessWidget {
  const OfferThumbStrip({
    super.key,
    required this.photos,
    required this.selected,
    required this.onSelect,
  });

  final List<Uint8List> photos;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    if (photos.length < 2) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        spacing: 10,
        children: [
          for (var i = 0; i < photos.length; i++)
            Semantics(
              button: true,
              selected: i == selected,
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: PsDurations.panel,
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      width: 2,
                      color: i == selected ? PsBrand.link : PsBrand.fieldBorder,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      photos[i],
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
