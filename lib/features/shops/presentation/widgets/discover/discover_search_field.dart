import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/data/discover_providers.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Champ de recherche : applique le texte 300 ms après la dernière frappe.
class DiscoverSearchField extends ConsumerStatefulWidget {
  const DiscoverSearchField({super.key});

  @override
  ConsumerState<DiscoverSearchField> createState() =>
      _DiscoverSearchFieldState();
}

class _DiscoverSearchFieldState extends ConsumerState<DiscoverSearchField> {
  final _controller = TextEditingController();
  Timer? _debounce;

  void _apply(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(discoverQueryProvider.notifier).setText(value.trim());
    });
  }

  void _clear() {
    _controller.clear();
    _debounce?.cancel();
    ref.read(discoverQueryProvider.notifier).setText('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(999),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (_, value, _) => TextField(
        controller: _controller,
        onChanged: _apply,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 15.5, color: Colors.white),
        decoration: InputDecoration(
          hintText: l10n.discoverSearchHint,
          hintStyle: const TextStyle(color: PsBrand.fieldHint),
          filled: true,
          fillColor: PsBrand.fieldFill,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: const Padding(
            padding: EdgeInsets.all(13),
            child: PsIcon(PsIconName.search, size: 22, outlined: true),
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: l10n.discoverClear,
                  onPressed: _clear,
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                ),
          border: _border(PsBrand.fieldBorder),
          enabledBorder: _border(PsBrand.fieldBorder),
          focusedBorder: _border(PsBrand.fieldBorderFocus),
        ),
      ),
    );
  }
}
