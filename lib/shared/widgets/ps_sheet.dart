import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

// Valeurs de la maquette M01 (playshop-modals-glass-14).
const _scrim = Color(0xA306060A); // rgba(6,6,10,.64)
const _fill = Color(0xD620212C); // rgba(32,33,44,.84)
const _border = PsColors.white14; // blanc .14
const _shadow = PsColors.black55; // noir .55
const _radius = BorderRadius.all(Radius.circular(34));

/// Feuille flottante en verre. Le contenu doit pouvoir défiler.
Future<T?> showPsSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: _scrim,
    builder: (ctx) => _PsSheetFrame(child: builder(ctx)),
  );
}

class _PsSheetFrame extends StatelessWidget {
  const _PsSheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final bottom = (keyboard > 0 ? keyboard : safeBottom) + 8;

    return Padding(
      padding: EdgeInsets.fromLTRB(8, 0, 8, bottom),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(color: _shadow, blurRadius: 60, offset: Offset(0, 24)),
          ],
        ),
        child: ClipRRect(
          borderRadius: _radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _fill,
                borderRadius: _radius,
                border: Border.all(color: _border),
              ),
              child: Stack(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        width: 60,
                        height: 5,
                        decoration: BoxDecoration(
                          color: PsColors.white25,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Flexible(child: child),
                    ],
                  ),
                  // Reflet fin en haut (le « inset 0 1px » de la maquette).
                  const Positioned(
                    top: 0,
                    left: 28,
                    right: 28,
                    height: 1,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              PsColors.whiteClear,
                              PsColors.white20,
                              PsColors.whiteClear,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
