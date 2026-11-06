import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Champ de formulaire des écrans d'authentification et de profil :
/// pilule sombre, icône à gauche, bouton œil pour les mots de passe.
/// Multiligne (`maxLines` > 1) : coins moins arrondis.
class PsTextField extends StatefulWidget {
  const PsTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onSubmitted,
    this.enabled = true,
    this.showLabel = '',
    this.hideLabel = '',
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  /// Libellés d'accessibilité du bouton œil (déjà traduits).
  final String showLabel;
  final String hideLabel;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final TextCapitalization textCapitalization;

  @override
  State<PsTextField> createState() => _PsTextFieldState();
}

class _PsTextFieldState extends State<PsTextField> {
  bool _hidden = true;

  bool get _multiline => !widget.obscure && widget.maxLines != 1;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(_multiline ? 24 : PsRadius.pill),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final obscured = widget.obscure && _hidden;

    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: obscured,
      keyboardType: _multiline ? TextInputType.multiline : widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
      inputFormatters: widget.inputFormatters,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      minLines: widget.obscure ? null : widget.minLines,
      maxLength: widget.maxLength,
      // Pas de correction/suggestion sur e-mails et mots de passe.
      autocorrect:
          !widget.obscure && widget.keyboardType != TextInputType.emailAddress,
      enableSuggestions: !widget.obscure,
      cursorColor: PsBrand.fieldBorderFocus,
      style: const TextStyle(fontSize: 15, color: Colors.white),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: const TextStyle(fontSize: 15, color: PsBrand.fieldHint),
        filled: true,
        fillColor: PsBrand.fieldFill,
        counterStyle: const TextStyle(fontSize: 12, color: PsBrand.fieldHint),
        contentPadding: EdgeInsets.symmetric(
          vertical: _multiline ? 16 : 17,
          horizontal: 8,
        ),
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: _multiline ? 52 : 0),
          child: Icon(widget.icon, color: Colors.white, size: 22),
        ),
        suffixIcon: widget.obscure
            ? IconButton(
                tooltip: _hidden ? widget.showLabel : widget.hideLabel,
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: Icon(
                  _hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: PsBrand.fieldHint,
                  size: 21,
                ),
              )
            : null,
        border: _border(PsBrand.fieldBorder),
        enabledBorder: _border(PsBrand.fieldBorder),
        disabledBorder: _border(PsBrand.fieldBorder),
        focusedBorder: _border(PsBrand.fieldBorderFocus, 1.6),
        errorBorder: _border(PsBrand.error),
        focusedErrorBorder: _border(PsBrand.error, 1.6),
        errorStyle: const TextStyle(fontSize: 12.5, color: PsBrand.error),
        errorMaxLines: 2,
      ),
    );
  }
}
