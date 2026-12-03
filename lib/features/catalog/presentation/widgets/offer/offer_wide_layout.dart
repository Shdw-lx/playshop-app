import 'package:flutter/material.dart';

/// Fiche produit sur grand écran : photo (et miniatures) à gauche, informations
/// à droite avec les boutons « Message » / « Acheter » toujours visibles.
class OfferWideLayout extends StatelessWidget {
  const OfferWideLayout({
    super.key,
    required this.topBar,
    required this.gallery,
    required this.thumbs,
    required this.details,
    required this.bottomBar,
  });

  final Widget topBar;
  final Widget gallery;
  final Widget thumbs;
  final Widget details;
  final Widget bottomBar;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 28,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      topBar,
                      const SizedBox(height: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: gallery,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Align(alignment: Alignment.centerLeft, child: thumbs),
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      Expanded(child: SingleChildScrollView(child: details)),
                      bottomBar,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
