import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_shadow_frame.dart';

/// Onglets en pilule de verre : la pastille violette glisse sous l'onglet
/// choisi, puis le contenu change. Quand il y en a trop pour la largeur, la
/// barre défile.
class PsSlidingTabs extends StatefulWidget {
  const PsSlidingTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.minItemWidth = 112,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Largeur minimale d'un onglet (en dessous, la barre défile).
  final double minItemWidth;

  @override
  State<PsSlidingTabs> createState() => _PsSlidingTabsState();
}

class _PsSlidingTabsState extends State<PsSlidingTabs> {
  late int _visual = widget.selected;
  Timer? _timer;

  @override
  void didUpdateWidget(PsSlidingTabs old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _visual = widget.selected;
  }

  /// La pastille part tout de suite ; le contenu (lourd) change ensuite, pour
  /// que le mouvement reste fluide.
  void _tap(int i) {
    if (i == _visual) return;
    setState(() => _visual = i);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 200), () {
      widget.onChanged(i);
      // Si le parent n'a pas changé d'onglet, la pastille revient.
      if (mounted && widget.selected != i) {
        setState(() => _visual = widget.selected);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final n = widget.labels.length;

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: PsGlass.fill,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x24FFFFFF)),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(4),
            child: LayoutBuilder(
              builder: (context, c) {
                final w = math.max(c.maxWidth / n, widget.minItemWidth);
                // Garde la police du thème (un DefaultTextStyle la remplace).
                final base = DefaultTextStyle.of(context).style;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: w * n,
                    height: 34,
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOutCubicEmphasized,
                          left: _visual * w,
                          width: w,
                          top: 0,
                          bottom: 0,
                          child: const _Pill(),
                        ),
                        Row(
                          children: [
                            for (var i = 0; i < n; i++)
                              SizedBox(
                                width: w,
                                child: Semantics(
                                  button: true,
                                  selected: _visual == i,
                                  label: widget.labels[i],
                                  excludeSemantics: true,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _tap(i),
                                    child: Center(
                                      child: AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        style: base.merge(
                                          PsText.secondary.copyWith(
                                            fontSize: 13,
                                            fontWeight: _visual == i
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: _visual == i
                                                ? p.textPrimary
                                                : const Color(0xFFCBD5E1),
                                          ),
                                        ),
                                        child: Text(
                                          widget.labels[i],
                                          maxLines: 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Positioned(
            top: 0,
            left: 18,
            right: 18,
            height: 1,
            child: _Highlight(alpha: 0x33),
          ),
        ],
      ),
    );
  }
}

/// Pastille violette en verre, liseré clair en haut, ombre douce dehors.
class _Pill extends StatelessWidget {
  const _Pill();

  @override
  Widget build(BuildContext context) {
    return PsShadowFrame(
      radius: 17,
      shadows: const [
        BoxShadow(
          color: Color(0x66000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0x4D7C3AED),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0x2EFFFFFF)),
              ),
            ),
          ),
          const Positioned(
            top: 0,
            left: 14,
            right: 14,
            height: 1,
            child: _Highlight(alpha: 0x4D),
          ),
        ],
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({required this.alpha});
  final int alpha;

  @override
  Widget build(BuildContext context) {
    final c = Color.fromARGB(alpha, 255, 255, 255);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c.withValues(alpha: 0), c, c.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
