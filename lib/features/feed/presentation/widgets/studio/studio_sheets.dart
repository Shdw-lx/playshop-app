import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;
const _white = PsColors.textPrimary;
const _violet = PsColors.violet400;

/// Feuille de choix (vitesse, filtre) : renvoie la valeur touchée.
Future<T?> showStudioChoice<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  required T current,
}) {
  return showPsSheet<T>(
    context,
    builder: (ctx) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          _Title(title),
          const SizedBox(height: 5),
          for (final (value, label) in options)
            Material(
              color: _glass,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: _line),
              ),
              child: InkWell(
                onTap: () => Navigator.of(ctx).pop(value),
                child: SizedBox(
                  height: 54,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: _white,
                            ),
                          ),
                        ),
                        if (value == current)
                          const Icon(Icons.check_rounded, color: _violet),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Saisie d'un texte. Renvoie le texte, une chaîne vide pour le supprimer,
/// ou null si on annule.
Future<String?> showStudioText(BuildContext context, {String initial = ''}) {
  return showPsSheet<String>(
    context,
    builder: (ctx) => _TextSheet(initial: initial),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: _white,
      ),
    ),
  );
}

class _TextSheet extends StatefulWidget {
  const _TextSheet({required this.initial});
  final String initial;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Title(l10n.studioText),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: _glass,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: _line),
            ),
            child: TextField(
              controller: _c,
              autofocus: true,
              maxLength: 60,
              style: const TextStyle(fontSize: 15, color: _white),
              decoration: InputDecoration(
                hintText: l10n.studioTextHint,
                hintStyle: const TextStyle(color: PsColors.slate500),
                filled: false,
                fillColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                counterStyle: const TextStyle(
                  fontSize: 11,
                  color: PsColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              if (widget.initial.isNotEmpty)
                Expanded(
                  child: _Btn(
                    label: l10n.studioTextDelete,
                    color: PsColors.danger,
                    onTap: () => Navigator.of(context).pop(''),
                  ),
                ),
              Expanded(
                child: _Btn(
                  label: l10n.studioTextOk,
                  gradient: true,
                  onTap: () => Navigator.of(context).pop(_c.text.trim()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({
    required this.label,
    required this.onTap,
    this.gradient = false,
    this.color = _white,
  });

  final String label;
  final VoidCallback onTap;
  final bool gradient;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: gradient ? null : PsColors.white8,
    clipBehavior: Clip.antiAlias,
    shape: const StadiumBorder(),
    child: Ink(
      decoration: gradient
          ? const BoxDecoration(
              gradient: LinearGradient(
                colors: [PsColors.accent, PsColors.accentBlue],
              ),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: gradient ? _white : color,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
