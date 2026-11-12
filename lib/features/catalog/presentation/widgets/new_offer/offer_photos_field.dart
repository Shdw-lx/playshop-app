import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Photos du produit : miniatures retirables + case « ajouter » (3 maximum).
class OfferPhotosField extends StatelessWidget {
  const OfferPhotosField({
    super.key,
    required this.photos,
    required this.onAdd,
    required this.onRemove,
    required this.showError,
  });

  static const maxPhotos = 3;

  final List<Uint8List> photos;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final bool showError;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.newOfferPhotosLabel,
          style: const TextStyle(fontSize: 12.5, color: PsBrand.fieldHint),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < photos.length; i++)
              _Thumb(
                bytes: photos[i],
                label: l10n.offerRemovePhoto,
                onRemove: () => onRemove(i),
              ),
            if (photos.length < maxPhotos)
              Semantics(
                button: true,
                label: l10n.offerAddPhoto,
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onAdd,
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: PsBrand.fieldFill,
                      border: Border.all(
                        color: showError ? PsBrand.error : PsBrand.fieldBorder,
                      ),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 30,
                      color: PsBrand.link,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (showError) ...[
          const SizedBox(height: 6),
          Text(
            l10n.newOfferPhotoRequired,
            style: const TextStyle(fontSize: 12.5, color: PsBrand.error),
          ),
        ],
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.bytes,
    required this.label,
    required this.onRemove,
  });

  final Uint8List bytes;
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Semantics(
              button: true,
              label: label,
              excludeSemantics: true,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: Colors.white,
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
