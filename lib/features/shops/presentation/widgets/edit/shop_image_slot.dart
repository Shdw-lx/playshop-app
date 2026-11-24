import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Un emplacement d'image (logo ou couverture) : aperçu, changer, retirer.
/// `bytes` = image choisie, pas encore envoyée ; sinon `url` = image actuelle.
class ShopImageSlot extends StatelessWidget {
  const ShopImageSlot({
    super.key,
    required this.label,
    required this.aspectRatio,
    required this.bytes,
    required this.url,
    required this.onPick,
    required this.onRemove,
    required this.enabled,
    this.width,
  });

  final String label;
  final double aspectRatio;
  final Uint8List? bytes;
  final String? url;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final bool enabled;
  final double? width;

  Widget _preview() {
    if (bytes != null) return Image.memory(bytes!, fit: BoxFit.cover);
    if (url != null) {
      return PsMediaFrame(
        gradient: PsBrand.fallbackMedia,
        imageUrl: url,
        radius: 0,
      );
    }
    return const ColoredBox(
      color: PsBrand.fieldFill,
      child: Center(
        child: Icon(
          Icons.add_photo_alternate_outlined,
          color: PsBrand.fieldHint,
          size: 34,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasImage = bytes != null || url != null;

    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: PsBrand.fieldHint,
              ),
            ),
          ),
          Semantics(
            button: true,
            label: '${l10n.shopImageChange} – $label',
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _preview(),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(onTap: enabled ? onPick : null),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Wrap(
            children: [
              TextButton(
                onPressed: enabled ? onPick : null,
                style: TextButton.styleFrom(foregroundColor: PsBrand.link),
                child: Text(l10n.shopImageChange),
              ),
              if (hasImage)
                TextButton(
                  onPressed: enabled ? onRemove : null,
                  style: TextButton.styleFrom(foregroundColor: PsBrand.error),
                  child: Text(l10n.shopImageRemove),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
