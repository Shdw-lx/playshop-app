import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_dock.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_panel.dart';

/// Panneau des commentaires d'une publication (maquette 30), en feuille du bas.
/// Si le panneau est déjà affiché à côté du média (grand écran), ne fait rien.
Future<void> showCommentsSheet(BuildContext context, String postId) {
  final toggle = CommentsDock.maybeToggle(context);
  if (toggle != null) {
    toggle(); // grand écran : ouvre/ferme la colonne de commentaires
    return Future.value();
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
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
        height: MediaQuery.sizeOf(context).height * .72,
        child: CommentsPanel(postId: postId),
      ),
    );
  }
}
