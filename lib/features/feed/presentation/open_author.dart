import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Une boutique ouvre sa vitrine ; une personne ouvre son profil
/// (le mien si c'est moi).
void openAuthorProfile(BuildContext context, Post post) {
  final authorId = post.authorId;
  if (post.authorIsShop && authorId != null) {
    context.push(AppRoutes.shopPath(authorId));
    return;
  }
  final handle = post.authorHandle;
  if (post.isMine) {
    context.go(AppRoutes.profile);
  } else if (handle != null && handle.isNotEmpty) {
    context.push(
      AppRoutes.publicProfilePath(
        handle.replaceFirst('@', ''),
        userId: authorId,
      ),
    );
  } else {
    PsToast.info(context, AppLocalizations.of(context).commonComingSoon);
  }
}
