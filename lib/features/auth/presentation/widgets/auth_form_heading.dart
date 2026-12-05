import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_scaffold.dart';

/// Titre et sous-titre d'un formulaire d'authentification : alignés à gauche
/// quand la colonne d'accueil est affichée (maquettes), centrés sinon.
/// [trailing] se place après le titre (ex. la main qui salue).
class AuthFormHeading extends StatelessWidget {
  const AuthFormHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final split = AuthSplitScope.of(context);
    final align = split ? TextAlign.start : TextAlign.center;
    return Column(
      crossAxisAlignment: split
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Semantics(
          header: true,
          label: title,
          child: ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                children: [
                  TextSpan(text: title),
                  if (trailing != null) ...[
                    const TextSpan(text: ' '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: trailing!,
                    ),
                  ],
                ],
              ),
              textAlign: align,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: align,
          style: const TextStyle(fontSize: 15, color: PsBrand.bodyText),
        ),
      ],
    );
  }
}
