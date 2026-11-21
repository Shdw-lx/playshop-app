import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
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
    final me = comment.isMine ? ref.watch(myProfileProvider).value : null;
    final name = me?.displayName ?? comment.authorName;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        FeedAvatar(
          name: name,
          bytes: me?.avatarBytes,
          url: me?.avatarUrl ?? comment.authorAvatarUrl,
          size: 36,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  children: [
                    TextSpan(
                      text: '  ${postTimeAgo(context, comment.createdAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: PsBrand.fieldHint,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                comment.text,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.35,
                  color: Colors.white,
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
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: PsBrand.fieldHint,
            ),
          ),
      ],
    );
  }
}
