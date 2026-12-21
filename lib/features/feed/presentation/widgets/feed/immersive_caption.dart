import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _shadow = [Shadow(blurRadius: 8, color: Colors.black87)];

/// Ligne de l'auteur : avatar, nom, « + Suivre », menu « ⋯ ».
class ImmersiveAuthor extends StatelessWidget {
  const ImmersiveAuthor({
    super.key,
    required this.avatar,
    required this.name,
    required this.onOpen,
    required this.onFollow,
    required this.onMore,
    this.showFollow = true,
  });

  final Widget avatar;
  final String name;
  final VoidCallback onOpen;
  final VoidCallback onFollow;
  final VoidCallback onMore;
  final bool showFollow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                Flexible(
                  child: Semantics(
                    button: true,
                    label: name,
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: onOpen,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 10,
                        children: [
                          avatar,
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                shadows: _shadow,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (showFollow)
                  Semantics(
                    button: true,
                    label: l10n.immersiveFollow,
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onFollow,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x807C3AED),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: PsColors.white20),
                        ),
                        child: Text(
                          '+ ${l10n.immersiveFollow}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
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
        Semantics(
          button: true,
          label: l10n.immersiveMore,
          excludeSemantics: true,
          child: InkResponse(
            onTap: onMore,
            radius: 22,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: PsColors.surfaceGlassStrong,
                border: Border.all(color: PsColors.white14),
              ),
              child: const Icon(
                Icons.more_horiz_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Texte de la publication (3 lignes maximum).
class ImmersiveText extends StatelessWidget {
  const ImmersiveText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w400,
        color: Colors.white,
        shadows: _shadow,
      ),
    );
  }
}
