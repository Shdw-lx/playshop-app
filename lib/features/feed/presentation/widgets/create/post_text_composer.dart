import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _muted = PsColors.textSecondary;
const _white = PsColors.textPrimary;
const _max = 1000;

// Les 5 fonds de la maquette P4 (le premier est celui utilisé aujourd'hui).
const _backgrounds = <List<Color>>[
  [PsColors.accent, PsColors.indigoDeep],
  [PsColors.warm, PsColors.amberDeep],
  [PsColors.accentBlue, PsColors.indigoDeep],
  [PsColors.amberDeep, Color(0xFF2B2D37)],
  [PsColors.accent, PsColors.warm],
];

/// Publication texte (P4) : grande carte à écrire, compteur et choix du fond.
class PostTextComposer extends StatelessWidget {
  const PostTextComposer({
    super.key,
    required this.controller,
    required this.onSoon,
  });

  final TextEditingController controller;

  /// Le serveur n'a pas encore de champ « fond » : les autres fonds sont
  /// annoncés comme « bientôt » plutôt que simulés.
  final VoidCallback onSoon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Card(controller: controller, hint: l10n.createPostTextHint),
        Padding(
          padding: const EdgeInsets.only(top: 8, right: 8),
          child: Align(
            alignment: Alignment.centerRight,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, v, _) => Text(
                '${v.text.characters.length} / $_max',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: _muted,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 4, bottom: 10),
          child: Text(
            l10n.createPostBackground,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _muted,
            ),
          ),
        ),
        Row(
          spacing: 10,
          children: [
            for (var i = 0; i < _backgrounds.length; i++)
              _Swatch(
                colors: _backgrounds[i],
                selected: i == 0,
                onTap: i == 0 ? null : onSoon,
              ),
          ],
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: Container(
        height: 340,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _backgrounds[0],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(.6, -.8),
                  radius: 1.1,
                  colors: [Color(0x38FFFFFF), PsColors.whiteClear],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 20),
              child: TextField(
                controller: controller,
                expands: true,
                minLines: null,
                maxLines: null,
                maxLength: _max,
                textAlignVertical: TextAlignVertical.top,
                textCapitalization: TextCapitalization.sentences,
                cursorColor: _white,
                buildCounter: (
                  _, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) => null,
                style: const TextStyle(
                  fontSize: 24,
                  height: 1.33,
                  fontWeight: FontWeight.w800,
                  color: _white,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: Color(0x99F8FAFC)),
                  filled: false,
                  fillColor: Colors.transparent,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.colors, required this.selected, this.onTap});

  final List<Color> colors;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(
          width: 3,
          color: selected ? _white : const Color(0x2EFFFFFF),
        ),
      ),
    ),
  );
}
