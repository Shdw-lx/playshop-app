import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Champ à choisir (catégorie, tailles) : on touche, une fenêtre s'ouvre.
/// La valeur reste dans le `controller`, comme pour un champ texte.
class OfferPickField extends StatelessWidget {
  const OfferPickField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.onTap,
    this.validator,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final VoidCallback onTap;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final text = controller.text.trim();
        return FormField<String>(
          initialValue: text,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          builder: (state) {
            if (state.value != text) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (state.mounted) state.didChange(text);
              });
            }
            final error = state.errorText;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 6, bottom: 8),
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: PsBrand.fieldHint,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: label,
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: PsBrand.fieldFill,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: error == null
                              ? PsBrand.fieldBorder
                              : PsBrand.error,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              text.isEmpty ? hint : text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                color: text.isEmpty
                                    ? PsBrand.fieldHint
                                    : Colors.white,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: PsBrand.fieldHint,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 6, 0, 0),
                    child: Text(
                      error,
                      style: const TextStyle(
                        fontSize: 12,
                        color: PsBrand.error,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
