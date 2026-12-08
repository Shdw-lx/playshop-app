import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// La bande d'options du « + » : photo, appareil photo, produit, cadeau.
class ChatActionsTray extends StatelessWidget {
  const ChatActionsTray({
    super.key,
    required this.onPhoto,
    required this.onCamera,
    required this.onOther,
  });

  final VoidCallback onPhoto;
  final VoidCallback onCamera;

  /// Produit et cadeau : pas encore disponibles.
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = [
      (Icons.image_outlined, l10n.chatActionPhoto, onPhoto),
      (Icons.photo_camera_outlined, l10n.chatActionCamera, onCamera),
      (Icons.shopping_bag_outlined, l10n.chatActionProduct, onOther),
      (Icons.card_giftcard_rounded, l10n.chatActionGift, onOther),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xCC15123A),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PsBrand.fieldBorder),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        runSpacing: 12,
        children: [
          for (final (icon, label, onTap) in actions)
            Semantics(
              button: true,
              label: label,
              excludeSemantics: true,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: onTap,
                  child: SizedBox(
                    width: 84,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Ink(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: PsBrand.vivid,
                          ),
                          child: Icon(icon, color: Colors.white),
                        ),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.white,
                          ),
                        ),
                      ],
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
