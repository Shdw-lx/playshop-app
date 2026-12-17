import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/sign_in_gate.dart';
import 'package:playshop_app/features/feed/data/comment_providers.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Champ « Ajouter un commentaire » + bouton d'envoi (maquette H1).
class CommentComposer extends ConsumerStatefulWidget {
  const CommentComposer({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends ConsumerState<CommentComposer> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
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
    final p = context.ps;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: ListenableBuilder(
        listenable: _focus,
        builder: (_, _) => AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 52,
          padding: const EdgeInsets.fromLTRB(18, 0, 6, 0),
          decoration: BoxDecoration(
            color: PsGlass.fill,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: _focus.hasFocus
                  ? const Color(0xFF8B5CF6)
                  : const Color(0x24FFFFFF),
              width: _focus.hasFocus ? 1.5 : 1,
            ),
          ),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  focusNode: _focus,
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
                  style: PsText.body.copyWith(color: p.textPrimary),
                  decoration: InputDecoration(
                    hintText: l10n.commentsHint,
                    hintStyle: PsText.body.copyWith(color: p.textSecondary),
                    isCollapsed: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: l10n.commentsSend,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: _busy ? null : _send,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: _busy ? .5 : 1,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)],
                        ),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
