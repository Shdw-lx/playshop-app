import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Sous la photo : miniatures 72 px (3 maximum) puis les points de position.
class OfferThumbStrip extends StatelessWidget {
  const OfferThumbStrip({
    super.key,
    required this.photos,
    required this.selected,
    required this.onSelect,
  });

  final List<String> photos;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    if (photos.length < 2) return const SizedBox.shrink();
    final p = context.ps;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 24,
            children: [
              for (var i = 0; i < photos.length; i++)
                Semantics(
                  button: true,
                  selected: i == selected,
                  child: GestureDetector(
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: PsDurations.panel,
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          width: 2,
                          color: i == selected
                              ? p.textPrimary
                              : Colors.white.withValues(alpha: .14),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: PsMediaFrame(
                          gradient: PsBrand.fallbackMedia,
                          imageUrl: photos[i],
                          radius: 0,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                for (var i = 0; i < photos.length; i++)
                  AnimatedContainer(
                    duration: PsDurations.panel,
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == selected ? p.textPrimary : null,
                      border: i == selected
                          ? null
                          : Border.all(
                              width: 1.5,
                              color: const Color(0xFF6B7280),
                            ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
