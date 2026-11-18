import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Ajouter une photo (actif), une vidéo ou un produit (bientôt).
/// Ajouter une photo ou un produit (actifs), une vidéo (bientôt).
class PostToolbar extends StatelessWidget {
  const PostToolbar({
    super.key,
    required this.onPhoto,
    required this.onProduct,
    required this.onSoon,
  });

  final VoidCallback onPhoto;
  final VoidCallback onProduct;
  final VoidCallback onSoon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        _Tool(PsIconName.photo, l10n.feedComposerPhoto, onPhoto),
        const SizedBox(width: 8),
        _Tool(PsIconName.video, l10n.feedComposerVideo, onSoon),
        const SizedBox(width: 8),
        _Tool(PsIconName.marketBag, l10n.feedComposerProduct, onProduct),
      ],
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool(this.icon, this.label, this.onTap);
  final PsIconName icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: PsBrand.fieldBorder),
            ),
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PsIcon(icon, size: 18, outlined: true),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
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
