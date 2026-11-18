import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _shadow = [Shadow(blurRadius: 8, color: Colors.black87)];

/// Pastille « Pourquoi cette publication ? ».
class ImmersiveWhyPill extends StatelessWidget {
  const ImmersiveWhyPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).immersiveWhy;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: .55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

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
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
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
                      borderRadius: BorderRadius.circular(14),
                      onTap: onFollow,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: PsBrand.violet.withValues(alpha: .9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '+ ${l10n.immersiveFollow}',
                          style: const TextStyle(
                            fontSize: 12.5,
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
        IconButton(
          tooltip: l10n.immersiveMore,
          onPressed: onMore,
          icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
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
        fontSize: 15,
        height: 1.4,
        color: Colors.white,
        shadows: _shadow,
      ),
    );
  }
}
