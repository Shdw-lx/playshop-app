import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_time.dart';
import 'package:playshop_app/features/profile/data/profile_providers.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Auteur, @pseudo, date et menu (supprimer) d'une publication.
class PostHeader extends ConsumerWidget {
  const PostHeader({
    super.key,
    required this.post,
    required this.onDelete,
    required this.onOpen,
  });

  final Post post;
  final VoidCallback onDelete;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Mes publications suivent mon profil (nom et avatar à jour).
    final me = post.isMine ? ref.watch(myProfileProvider).value : null;
    final name = me?.displayName ?? post.authorName;
    final rawHandle = me?.handle ?? post.authorHandle;
    final handle = (rawHandle == null || rawHandle.isEmpty)
        ? null
        : (rawHandle.startsWith('@') ? rawHandle : '@$rawHandle');
    final time = postTimeAgo(context, post.createdAt);

    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onOpen,
            child: Row(
              children: [
                FeedAvatar(
                  name: name,
                  bytes: me?.avatarBytes,
                  url: me?.avatarUrl ?? post.authorAvatarUrl,
                  size: 42,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.bodyStrong.copyWith(
                          fontWeight: FontWeight.w800,
                          color: context.ps.textPrimary,
                        ),
                      ),
                      Text(
                        handle == null ? time : '$handle · $time',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.caption.copyWith(
                          color: context.ps.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (post.isMine)
          PopupMenuButton<String>(
            tooltip: l10n.postMenu,
            color: const Color(0xFF20212C),
            icon: const PsIcon(PsIconName.more, size: 22, outlined: true),
            onSelected: (_) => onDelete(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  l10n.postDelete,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
