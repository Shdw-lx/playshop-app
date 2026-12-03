import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// « Brouillon repris » avec la possibilité de repartir de zéro.
class DraftResumedBanner extends StatelessWidget {
  const DraftResumedBanner({super.key, required this.onRestart});

  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Semantics(
      container: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(
          color: PsBrand.violet.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PsBrand.violet.withValues(alpha: .45)),
        ),
        child: Row(
          spacing: 10,
          children: [
            const Icon(Icons.edit_note_rounded, color: Colors.white),
            Expanded(
              child: Text(
                l10n.createShopResumed,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            TextButton(
              onPressed: onRestart,
              child: Text(
                l10n.createShopRestart,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: PsBrand.link,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
