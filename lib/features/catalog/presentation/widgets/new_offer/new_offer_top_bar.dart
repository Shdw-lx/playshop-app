import 'package:flutter/material.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';

/// Barre du haut : retour + titre.
class NewOfferTopBar extends StatelessWidget {
  const NewOfferTopBar({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          PsBackButton(
            label: MaterialLocalizations.of(context).backButtonTooltip,
            circled: true,
            onPressed: onBack,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
