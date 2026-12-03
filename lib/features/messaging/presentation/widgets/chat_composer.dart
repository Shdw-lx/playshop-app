import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_actions_tray.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';

/// Barre de saisie : « + » (bande d'options), champ arrondi, envoi.
/// La bande se referme dès qu'on écrit : le champ garde toute sa largeur.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.onSend});

  final ValueChanged<String> onSend;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus && _open) setState(() => _open = false);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final value = _text.text.trim();
    if (value.isEmpty) return;
    widget.onSend(value);
    _text.clear();
  }

  void _toggle() {
    if (!_open) _focus.unfocus();
    setState(() => _open = !_open);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: c),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: _open
                  ? ChatActionsTray(
                      onPick: () {
                        setState(() => _open = false);
                        showComingSoon(context);
                      },
                    )
                  : const SizedBox(width: double.infinity),
            ),
            Row(
              spacing: 10,
              children: [
                _RoundButton(
                  label: _open ? l10n.chatCloseActions : l10n.chatAttach,
                  gradient: true,
                  onTap: _toggle,
                  child: AnimatedRotation(
                    turns: _open ? .125 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 2000,
                    textCapitalization: TextCapitalization.sentences,
                    buildCounter: (
                      _, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                    decoration: InputDecoration(
                      hintText: l10n.chatHint,
                      hintStyle: const TextStyle(color: PsBrand.fieldHint),
                      isDense: true,
                      filled: true,
                      fillColor: const Color(0xCC15123A),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      suffixIcon: IconButton(
                        tooltip: l10n.chatAttach,
                        onPressed: () => showComingSoon(context),
                        icon: const Icon(
                          Icons.sentiment_satisfied_alt_outlined,
                          color: PsBrand.bodyText,
                        ),
                      ),
                      border: border(PsBrand.fieldBorder),
                      enabledBorder: border(PsBrand.fieldBorder),
                      focusedBorder: border(PsBrand.fieldBorderFocus),
                    ),
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _text,
                  builder: (_, v, _) {
                    final ready = v.text.trim().isNotEmpty;
                    return _RoundButton(
                      label: l10n.chatSend,
                      gradient: true,
                      onTap: ready ? _send : null,
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.label,
    required this.gradient,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool gradient;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: gradient ? PsBrand.vivid : null,
            color: gradient ? null : PsBrand.fieldFill.withAlpha(0xCC),
            border: gradient ? null : Border.all(color: PsBrand.fieldBorder),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
