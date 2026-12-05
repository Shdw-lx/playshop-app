import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Bascule « Connexion | Inscription » (maquettes 05 / 06). Le segment actif
/// est en dégradé ; toucher l'autre appelle [onOther].
class AuthModeSwitch extends StatelessWidget {
  const AuthModeSwitch({
    super.key,
    required this.signInSelected,
    required this.onOther,
  });

  final bool signInSelected;
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: .10)),
      ),
      child: Row(
        children: [
          _Segment(
            label: l10n.authTabSignIn,
            selected: signInSelected,
            onTap: signInSelected ? null : onOther,
          ),
          _Segment(
            label: l10n.authTabSignUp,
            selected: !signInSelected,
            onTap: signInSelected ? onOther : null,
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: ExcludeSemantics(
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: AnimatedContainer(
              duration: PsDurations.panel,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: selected ? PsBrand.vivid : null,
                borderRadius: BorderRadius.circular(999),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: PsBrand.vividStart.withValues(alpha: .35),
                          blurRadius: 14,
                        ),
                      ]
                    : null,
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : PsBrand.bodyText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
