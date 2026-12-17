import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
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
  final _focus = FocusNode();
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
    _focus.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(PsGlass.radiusButton),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (_, value, _) => ListenableBuilder(
        listenable: _focus,
        builder: (_, _) => AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            boxShadow: _focus.hasFocus
                ? [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
                      blurRadius: 18,
                    ),
                  ]
                : const [],
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            onChanged: _apply,
            textInputAction: TextInputAction.search,
            cursorColor: p.accent,
            style: PsText.body.copyWith(color: p.textPrimary),
            decoration: InputDecoration(
              hintText: l10n.discoverSearchHint,
              hintStyle: PsText.body.copyWith(color: p.textSecondary),
              filled: true,
              fillColor: PsGlass.fill,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              prefixIcon: const Padding(
                padding: EdgeInsets.all(15),
                child: PsIcon(PsIconName.search, size: 22, outlined: true),
              ),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.discoverClear,
                      onPressed: _clear,
                      icon: Icon(Icons.close_rounded, color: p.textSecondary),
                    ),
              border: _border(PsGlass.border),
              enabledBorder: _border(PsGlass.border),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(
                  color: Color(0xFF8B5CF6),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
