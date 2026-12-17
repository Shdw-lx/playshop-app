import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_kind.dart';

const _glass = Color(0x8C1A1A22); // rgba(26,26,34,.55)
const _line = Color(0x1AFFFFFF); // blanc .10
const _muted = Color(0xFF9CA3AF);
const _violet = Color(0xFF7C3AED);
const _blue = Color(0xFF3B82F6);

/// « Que veux-tu publier ? » (S1) : quatre tuiles, brouillons, mes offres.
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
      (
        PostKind.video,
        Icons.play_arrow_rounded,
        l10n.createPostKindVideo,
        l10n.createPostKindVideoHint,
      ),
      (
        PostKind.photo,
        Icons.image_outlined,
        l10n.createPostKindPhoto,
        l10n.createPostKindPhotoHint,
      ),
      (
        PostKind.carousel,
        Icons.grid_view_rounded,
        l10n.createPostKindCarousel,
        l10n.createPostKindCarouselHint,
      ),
      (
        PostKind.text,
        Icons.title_rounded,
        l10n.createPostKindText,
        l10n.createPostKindTextHint,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.createPostChooseTitle,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFFF8FAFC),
            ),
          ),
        ),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.22,
          children: [
            for (final (kind, icon, label, hint) in tiles)
              _KindTile(
                icon: icon,
                label: label,
                hint: hint,
                onTap: () => onKind(kind),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _Row(
          icon: Icons.bookmark_border_rounded,
          iconColor: const Color(0xFFF5B544),
          title: l10n.createPostDrafts,
          subtitle: l10n.createPostSoon,
          onTap: onDrafts,
        ),
        const SizedBox(height: 12),
        _Row(
          icon: Icons.sell_outlined,
          iconColor: const Color(0xFFA78BFA),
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
      child: Material(
        color: _glass,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: _line),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_violet, _blue],
                    ),
                  ),
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const Spacer(),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF8FAFC),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: _glass,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: _line),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              spacing: 14,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: iconColor.withValues(alpha: .16),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFF8FAFC),
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: _muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
