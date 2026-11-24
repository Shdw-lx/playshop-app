import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_kind.dart';
import 'package:playshop_app/shared/widgets/ps_shortcut_row.dart';

/// « Que veux-tu publier ? » : quatre tuiles et la ligne Brouillons.
class PostKindPicker extends StatelessWidget {
  const PostKindPicker({
    super.key,
    required this.onKind,
    required this.onDrafts,
    required this.onOffers,
  });

  final ValueChanged<PostKind> onKind;
  final VoidCallback onDrafts;
  final VoidCallback onOffers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tiles = [
      (PostKind.video, Icons.videocam_outlined, l10n.createPostKindVideo),
      (PostKind.photo, Icons.image_outlined, l10n.createPostKindPhoto),
      (
        PostKind.carousel,
        Icons.view_carousel_outlined,
        l10n.createPostKindCarousel,
      ),
      (PostKind.text, Icons.chat_bubble_outline, l10n.createPostKindText),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.createPostChooseTitle,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: [
            for (final (kind, icon, label) in tiles)
              _KindTile(
                icon: icon,
                label: label,
                hint: l10n.createPostChoose,
                onTap: () => onKind(kind),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          button: true,
          label: l10n.createPostDrafts,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onDrafts,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: PsBrand.fieldFill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PsBrand.fieldBorder),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.bookmark_border_rounded,
                    color: PsBrand.amber,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.createPostDrafts,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          l10n.createPostSoon,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: PsBrand.fieldHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: PsBrand.fieldHint,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        PsShortcutRow(
          icon: Icons.sell_outlined,
          title: l10n.createPostOffers,
          subtitle: l10n.createPostOffersSub,
          onTap: onOffers,
        ),
      ],
    );
  }
}

class _KindTile extends StatelessWidget {
  const _KindTile({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: PsBrand.fieldFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: PsBrand.fieldBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: PsBrand.violet.withValues(alpha: .28),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const Spacer(),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                hint,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: PsBrand.fieldHint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
