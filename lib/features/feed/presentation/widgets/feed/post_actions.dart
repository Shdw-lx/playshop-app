import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Aimer, commenter, partager : trois colonnes égales, centrées.
class PostActions extends StatelessWidget {
  const PostActions({
    super.key,
    required this.post,
    required this.onLike,
    required this.onComment,
    required this.onShare,
  });

  final Post post;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;

  static const double _icon = 30;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final liked = post.likedByMe;

    return Row(
      children: [
        _Action(
          label: l10n.postLike,
          count: post.likeCount,
          onTap: onLike,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: PsIcon(
              PsIconName.love,
              key: ValueKey(liked),
              outlined: !liked,
              size: _icon,
            ),
          ),
        ),
        _Action(
          label: l10n.postComment,
          count: post.commentCount,
          onTap: onComment,
          icon: const PsIcon(PsIconName.chat, outlined: true, size: _icon),
        ),
        _Action(
          label: l10n.postShare,
          onTap: onShare,
          icon: const PsIcon(PsIconName.share, outlined: true, size: _icon),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.icon,
    required this.onTap,
    this.count,
  });

  final String label;
  final Widget icon;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: count == null ? label : '$label, $count',
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  if (count != null && count! > 0) ...[
                    const SizedBox(width: 8),
                    Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
