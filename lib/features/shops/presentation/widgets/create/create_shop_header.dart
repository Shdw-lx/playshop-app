import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

///import 'package:playshop_app/shared/widgets/ps_icon.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';

/// Barre du haut : bouton retour (verre) + titre centré.
class CreateShopTopBar extends StatelessWidget {
  const CreateShopTopBar({
    super.key,
    required this.title,
    required this.backLabel,
    required this.onBack,
  });

  final String title;
  final String backLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: PsBackButton(label: backLabel, onPressed: onBack),
            ),
            Semantics(
              header: true,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Trois segments qui se remplissent + « Étape 1 sur 3 ».
class CreateShopStepper extends StatelessWidget {
  const CreateShopStepper({
    super.key,
    required this.step,
    required this.total,
    required this.label,
  });

  final int step; // à partir de 0
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (var i = 0; i < total; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
                      child: AnimatedContainer(
                        duration: PsDurations.panel,
                        height: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: i <= step ? PsBrand.vivid : null,
                          color: i <= step ? null : PsBrand.dotOff,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: PsBrand.fieldHint),
            ),
          ],
        ),
      ),
    );
  }
}
