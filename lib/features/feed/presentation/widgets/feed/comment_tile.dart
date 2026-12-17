import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/feed/domain/comment.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_time.dart';

/// Un commentaire : avatar, nom, temps, texte, et « supprimer » si c'est le mien.
class CommentTile extends ConsumerWidget {
  const CommentTile({super.key, required this.comment, required this.onDelete});

  final Comment comment;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final me = comment.isMine ? ref.watch(myProfileProvider).value : null;
    final name = me?.displayName ?? comment.authorName;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        FeedAvatar(
          name: name,
          bytes: me?.avatarBytes,
          url: me?.avatarUrl ?? comment.authorAvatarUrl,
          size: 38,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text.rich(
                TextSpan(
                  text: name,
                  style: PsText.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFCBD5E1),
                  ),
                  children: [
                    TextSpan(
                      text: '  ${postTimeAgo(context, comment.createdAt)}',
                      style: PsText.caption.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                comment.text,
                style: PsText.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                  color: p.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (comment.isMine)
          IconButton(
            tooltip: l10n.commentsDelete,
            visualDensity: VisualDensity.compact,
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: p.textSecondary,
            ),
          ),
      ],
    );
  }
}
