import 'package:flutter/material.dart';

/// Fiche sur téléphone (maquette 2.1) : photo plein cadre avec les boutons du
/// haut posés dessus, miniatures et points dessous, carte de verre en bas.
/// Si l'écran est trop petit, la page défile.
class OfferPhoneLayout extends StatelessWidget {
  const OfferPhoneLayout({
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
    final inset = MediaQuery.paddingOf(context).bottom;

    return LayoutBuilder(
      builder: (context, box) {
        final photoHeight = (box.maxHeight * .44).clamp(260.0, 440.0);
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: photoHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    gallery,
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: topBar,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              thumbs,
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: details,
              ),
              SizedBox(height: inset + 20),
            ],
          ),
        );
      },
    );
  }
}
