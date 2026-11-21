import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/utils/country_name.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';

/// Champ « pays » : on choisit dans une liste, on ne tape plus rien.
/// `onPicked` reçoit le code ISO (« CM ») ; le champ affiche le nom.
class PsCountryField extends StatelessWidget {
  const PsCountryField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onPicked,
    this.validator,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onPicked;
  final String? Function(String?)? validator;
  final bool enabled;

  void _pick(BuildContext context) {
    FocusScope.of(context).unfocus();
    showCountryPicker(
      context: context,
      useSafeArea: true,
      onSelect: (c) {
        controller.text = countryName(context, c.countryCode);
        onPicked(c.countryCode);
      },
      countryListTheme: CountryListThemeData(
        backgroundColor: PsBrand.welcomeBackgroundTop,
        textStyle: const TextStyle(color: Colors.white),
        searchTextStyle: const TextStyle(color: Colors.white),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        bottomSheetHeight: MediaQuery.sizeOf(context).height * .72,
        inputDecoration: InputDecoration(
          hintStyle: const TextStyle(color: PsBrand.fieldHint),
          prefixIcon: const Icon(Icons.search, color: PsBrand.fieldHint),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: PsBrand.fieldBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: PsBrand.link),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: hint,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => _pick(context) : null,
        // Le champ ne reçoit pas le clavier : seule la liste fait choisir.
        child: AbsorbPointer(
          child: PsTextField(
            controller: controller,
            hint: hint,
            icon: Icons.public_rounded,
            enabled: enabled,
            validator: validator,
          ),
        ),
      ),
    );
  }
}
