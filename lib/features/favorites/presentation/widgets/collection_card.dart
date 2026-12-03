import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Une collection (maquette 75) : couverture, nom, nombre d'éléments.
class CollectionCard extends StatelessWidget {
  const CollectionCard({
    super.key,
    required this.seed,
    required this.title,
    required this.count,
    required this.onTap,
    this.coverUrl,
  });

  final String seed;
  final String title;
  final String count;
  final String? coverUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gradients = PsBrand.mediaGradients;
    return Semantics(
      button: true,
      label: '$title, $count',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PsMediaFrame(
              gradient: gradients[seed.hashCode.abs() % gradients.length],
              imageUrl: coverUrl,
              radius: 0,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xCC000000)],
                  stops: [.4, 1],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    count,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: onTap),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La carte « + Nouvelle collection ».
class NewCollectionCard extends StatelessWidget {
  const NewCollectionCard({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: PsBrand.fieldFill,
            borderRadius: radius,
            border: Border.all(color: PsBrand.fieldBorder),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Center(
              child: Text(
                '+ $label',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF9B7CFF),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
