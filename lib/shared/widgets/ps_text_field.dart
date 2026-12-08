import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Champ de saisie « verre ». Avec `label`, le libellé reste au-dessus de la
/// valeur ; sans `label` (anciens écrans), `hint` sert de libellé et monte
/// au-dessus dès que l'on écrit.
class PsTextField extends StatefulWidget {
  const PsTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.enabled = true,
    this.autofillHints,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.showLabel,
    this.hideLabel,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;

  /// Textes d'accessibilité du bouton œil (mot de passe).
  final String? showLabel;
  final String? hideLabel;

  @override
  State<PsTextField> createState() => _PsTextFieldState();
}

class _PsTextFieldState extends State<PsTextField> {
  late bool _hidden = widget.obscure;

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(PsGlass.radiusField),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget? _suffix(PsPalette p) {
    if (widget.obscure) {
      return IconButton(
        tooltip: _hidden
            ? (widget.showLabel ?? 'Afficher')
            : (widget.hideLabel ?? 'Masquer'),
        icon: Icon(
          _hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: p.textSecondary,
          size: 22,
        ),
        onPressed: () => setState(() => _hidden = !_hidden),
      );
    }
    if (widget.errorText != null) {
      return Icon(Icons.error_outline_rounded, color: p.danger, size: 22);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final hasLabel = widget.label != null;
    final multiline = widget.maxLines > 1 || (widget.minLines ?? 1) > 1;

    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      maxLength: widget.maxLength,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      minLines: widget.obscure ? null : widget.minLines,
      cursorColor: p.accent,
      style: PsText.body.copyWith(color: p.textPrimary),
      decoration: InputDecoration(
        labelText: hasLabel ? widget.label : widget.hint,
        hintText: hasLabel ? widget.hint : null,
        errorText: widget.errorText,
        counterText: multiline ? null : '',
        floatingLabelBehavior: hasLabel
            ? FloatingLabelBehavior.always
            : FloatingLabelBehavior.auto,
        labelStyle: PsText.body.copyWith(color: p.textSecondary),
        floatingLabelStyle: PsText.caption.copyWith(color: p.textSecondary),
        hintStyle: PsText.body.copyWith(
          color: p.textSecondary.withValues(alpha: 0.8),
        ),
        counterStyle: PsText.caption.copyWith(color: p.textSecondary),
        errorStyle: PsText.caption.copyWith(color: p.danger),
        filled: true,
        fillColor: PsGlass.fill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: PsSpacing.lg,
          vertical: 14,
        ),
        prefixIcon: widget.icon == null
            ? null
            : Icon(widget.icon, color: p.textSecondary, size: 22),
        suffixIcon: _suffix(p),
        border: _border(PsGlass.border),
        enabledBorder: _border(PsGlass.border),
        disabledBorder: _border(PsGlass.border),
        focusedBorder: _border(p.accent, 1.5),
        errorBorder: _border(p.danger),
        focusedErrorBorder: _border(p.danger, 1.5),
      ),
    );
  }
}
