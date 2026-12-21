import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _line = PsColors.white14;
const _violet = PsColors.accent;
const _white = PsColors.textPrimary;

/// Miniatures du carrousel (P2) : touche pour choisir, maintiens et glisse
/// pour changer l'ordre. La tuile « + » est en bout de ligne.
class CarouselThumbs extends StatelessWidget {
  const CarouselThumbs({
    super.key,
    required this.images,
    required this.index,
    required this.canAdd,
    required this.onSelect,
    required this.onReorder,
    required this.onAdd,
  });

  final List<Uint8List> images;
  final int index;
  final bool canAdd;
  final ValueChanged<int> onSelect;
  final ReorderCallback onReorder;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        buildDefaultDragHandles: false,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: images.length,
        // ignore: deprecated_member_use
        onReorder: onReorder,
        footer: canAdd ? _AddTile(onTap: onAdd) : null,
        itemBuilder: (_, i) => ReorderableDelayedDragStartListener(
          key: ObjectKey(images[i]),
          index: i,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _Thumb(
              bytes: images[i],
              number: i + 1,
              selected: i == index,
              onTap: () => onSelect(i),
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.bytes,
    required this.number,
    required this.selected,
    required this.onTap,
  });

  final Uint8List bytes;
  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 80,
      height: 104,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(width: 2, color: selected ? _violet : _line),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(bytes, fit: BoxFit.cover, cacheWidth: 200),
          Positioned(
            left: 6,
            top: 6,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? _violet : PsColors.surfaceGlassSolid,
              ),
              child: Text(
                '$number',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _white,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 80,
      height: 104,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(width: 2, color: PsColors.white25),
      ),
      child: const Icon(
        Icons.add_rounded,
        color: PsColors.textSecondary,
        size: 26,
      ),
    ),
  );
}
