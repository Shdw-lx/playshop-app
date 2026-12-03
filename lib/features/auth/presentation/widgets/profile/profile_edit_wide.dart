import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_glow_panel.dart';

/// Modifier le profil sur grand écran : une grande carte sans bordure, avec en
/// tête (bannière, photo), champs en grille, « Réinitialiser » + « Enregistrer ».
class ProfileEditWide extends StatelessWidget {
  const ProfileEditWide({
    super.key,
    required this.hero,
    required this.nameField,
    required this.handleField,
    required this.bioField,
    required this.countryField,
    required this.errorBanner,
    required this.save,
    required this.resetLabel,
    required this.onReset,
  });

  final Widget hero;
  final Widget nameField;
  final Widget handleField;
  final Widget bioField;
  final Widget countryField;
  final Widget errorBanner;
  final Widget save;
  final String resetLabel;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return PsGlowPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          hero,
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 12, 32, 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 18,
                  children: [
                    nameField,
                    handleField,
                    countryField,
                    bioField,
                    errorBanner,
                    const SizedBox(height: 6),
                    Row(
                      spacing: 20,
                      children: [
                        Expanded(
                          child: _ResetButton(
                            label: resetLabel,
                            onTap: onReset,
                          ),
                        ),
                        Expanded(child: save),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResetButton extends StatelessWidget {
  const _ResetButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(
          side: BorderSide(color: PsBrand.fieldBorderFocus, width: 1.4),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                const Icon(Icons.refresh_rounded, color: Colors.white),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
