import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Mon profil si c'est moi, sinon le profil public de l'auteur.
void openAuthorProfile(BuildContext context, Post post) {
  final handle = post.authorHandle;
  if (post.isMine) {
    context.go(AppRoutes.profile);
  } else if (handle != null && handle.isNotEmpty) {
    context.push(
      AppRoutes.publicProfilePath(
        handle.replaceFirst('@', ''),
        userId: post.authorId,
      ),
    );
  } else {
    PsToast.info(context, AppLocalizations.of(context).commonComingSoon);
  }
}
