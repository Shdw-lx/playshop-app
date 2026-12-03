import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// La bande d'options du « + » : photo, appareil photo, produit, cadeau.
class ChatActionsTray extends StatelessWidget {
  const ChatActionsTray({super.key, required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = [
      (Icons.image_outlined, l10n.chatActionPhoto),
      (Icons.photo_camera_outlined, l10n.chatActionCamera),
      (Icons.shopping_bag_outlined, l10n.chatActionProduct),
      (Icons.card_giftcard_rounded, l10n.chatActionGift),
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
          for (final (icon, label) in actions)
            Semantics(
              button: true,
              label: label,
              excludeSemantics: true,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: onPick,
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
