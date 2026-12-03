import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/messaging/data/messaging_providers.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Recherche d'une conversation (boutique ou personne), 300 ms après la frappe.
class ConversationSearchField extends ConsumerStatefulWidget {
  const ConversationSearchField({super.key});

  @override
  ConsumerState<ConversationSearchField> createState() => _State();
}

class _State extends ConsumerState<ConversationSearchField> {
  final _controller = TextEditingController();
  Timer? _debounce;

  void _apply(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => ref.read(conversationQueryProvider.notifier).set(value),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(999),
    borderSide: BorderSide(color: c),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: _controller,
      onChanged: _apply,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 15.5, color: Colors.white),
      decoration: InputDecoration(
        hintText: l10n.messagesSearchHint,
        hintStyle: const TextStyle(color: PsBrand.fieldHint),
        filled: true,
        fillColor: PsBrand.fieldFill,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: const Padding(
          padding: EdgeInsets.all(13),
          child: PsIcon(PsIconName.search, size: 22, outlined: true),
        ),
        border: _border(PsBrand.fieldBorder),
        enabledBorder: _border(PsBrand.fieldBorder),
        focusedBorder: _border(PsBrand.fieldBorderFocus),
      ),
    );
  }
}
