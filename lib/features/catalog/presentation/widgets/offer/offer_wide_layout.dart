import 'package:flutter/material.dart';

/// Fiche sur grand écran : photo (boutons posés dessus) et miniatures à
/// gauche, carte de détails à droite.
class OfferWideLayout extends StatelessWidget {
  const OfferWideLayout({
    super.key,
    required this.topBar,
    required this.gallery,
    required this.thumbs,
    required this.details,
  });

  final Widget topBar;
  final Widget gallery;
  final Widget thumbs;
  final Widget details;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(32),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              gallery,
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: topBar,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      thumbs,
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Center(child: SingleChildScrollView(child: details)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
