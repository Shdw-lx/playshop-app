import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

class ProfileTabs extends StatelessWidget {
  const ProfileTabs({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.labels,
  });
  final int selected;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 24,
    children: [
      for (var i = 0; i < labels.length; i++)
        // Flexible : sur un écran très étroit, l'onglet rétrécit et son
        // texte est tronqué au lieu de faire déborder la ligne.
        Flexible(
          child: Semantics(
            button: true,
            selected: selected == i,
            label: labels[i],
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onChanged(i),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: PsDurations.panel,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: selected == i
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected == i
                              ? Colors.white
                              : PsBrand.fieldHint,
                        ),
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AnimatedOpacity(
                        opacity: selected == i ? 1 : 0,
                        duration: PsDurations.panel,
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 16,
                          color: PsBrand.amber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
