import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/data/comment_providers.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/features/auth/presentation/widgets/sign_in_gate.dart';

/// Champ « Ajouter un commentaire » + bouton d'envoi.
class CommentComposer extends ConsumerStatefulWidget {
  const CommentComposer({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends ConsumerState<CommentComposer> {
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _busy) return;
    if (!await requireSignedIn(context, ref)) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(addCommentProvider)(widget.postId, text);
      _text.clear();
    } catch (_) {
      if (mounted) PsToast.error(context, l10n.commentsError);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: color),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _text,
              maxLength: 500,
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _send(),
              buildCounter: (
                _, {
                required currentLength,
                required isFocused,
                maxLength,
              }) => null,
              style: const TextStyle(fontSize: 15, color: Colors.white),
              decoration: InputDecoration(
                hintText: l10n.commentsHint,
                hintStyle: const TextStyle(color: PsBrand.fieldHint),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                enabledBorder: border(PsBrand.fieldBorder),
                focusedBorder: border(PsBrand.link),
                border: border(PsBrand.fieldBorder),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.commentsSend,
            onPressed: _busy ? null : _send,
            icon: const Icon(Icons.send_rounded, color: PsBrand.link),
          ),
        ],
      ),
    );
  }
}
