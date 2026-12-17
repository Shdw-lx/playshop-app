import 'package:flutter/material.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_dock.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_panel.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';

/// Panneau des commentaires d'une publication (maquette H1), en feuille
/// flottante. Si le panneau est déjà affiché à côté du média (grand écran),
/// ouvre/ferme cette colonne à la place.
Future<void> showCommentsSheet(BuildContext context, String postId) {
  final toggle = CommentsDock.maybeToggle(context);
  if (toggle != null) {
    toggle();
    return Future.value();
  }
  return showPsSheet<void>(
    context,
    builder: (_) => _CommentsSheet(postId: postId),
  );
}

class _CommentsSheet extends StatelessWidget {
  const _CommentsSheet({required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Le champ reste au-dessus du clavier.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .66,
        child: CommentsPanel(postId: postId),
      ),
    );
  }
}
