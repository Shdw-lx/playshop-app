import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_actions_tray.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_image_strip.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_round_button.dart';
import 'package:playshop_app/shared/utils/pick_chat_images.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Photos maximum par message.
const _maxImages = 4;

/// Barre de saisie : « + » (bande d'options), photos choisies, champ arrondi,
/// envoi. La bande se referme dès qu'on écrit : le champ garde sa largeur.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.onSend});

  final void Function(String text, List<Uint8List> images) onSend;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _images = <Uint8List>[];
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
    if (value.isEmpty && _images.isEmpty) return;
    widget.onSend(value, List.of(_images));
    _text.clear();
    setState(_images.clear);
  }

  void _toggle() {
    if (!_open) _focus.unfocus();
    setState(() => _open = !_open);
  }

  Future<void> _pick({required bool camera}) async {
    setState(() => _open = false);
    final room = _maxImages - _images.length;
    if (room <= 0) {
      PsToast.error(context, AppLocalizations.of(context).chatImageLimit);
      return;
    }
    final picked = await pickChatImages(camera: camera, max: room);
    if (!mounted || picked.isEmpty) return;
    setState(() => _images.addAll(picked));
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
                      onPhoto: () => _pick(camera: false),
                      onCamera: () => _pick(camera: true),
                      onOther: () {
                        setState(() => _open = false);
                        showComingSoon(context);
                      },
                    )
                  : const SizedBox(width: double.infinity),
            ),
            if (_images.isNotEmpty)
              ChatImageStrip(
                images: _images,
                onRemove: (i) => setState(() => _images.removeAt(i)),
              ),
            Row(
              spacing: 10,
              children: [
                ChatRoundButton(
                  label: _open ? l10n.chatCloseActions : l10n.chatAttach,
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
                    final ready =
                        v.text.trim().isNotEmpty || _images.isNotEmpty;
                    return ChatRoundButton(
                      label: l10n.chatSend,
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
