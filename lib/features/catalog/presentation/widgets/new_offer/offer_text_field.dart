import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Champ de formulaire : libellé au-dessus, champ arrondi dessous.
class OfferTextField extends StatelessWidget {
  const OfferTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction = TextInputAction.next,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: PsBrand.fieldHint),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textInputAction: textInputAction,
          style: const TextStyle(fontSize: 15.5, color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: PsBrand.fieldHint),
            filled: true,
            fillColor: PsBrand.fieldFill,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            errorStyle: const TextStyle(color: PsBrand.error),
            border: _border(PsBrand.fieldBorder),
            enabledBorder: _border(PsBrand.fieldBorder),
            focusedBorder: _border(PsBrand.fieldBorderFocus),
            errorBorder: _border(PsBrand.error),
            focusedErrorBorder: _border(PsBrand.error),
          ),
        ),
      ],
    );
  }
}
