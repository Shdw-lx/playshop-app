import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/profile/data/handle_checker.dart';

/// Ligne sous le champ « pseudo » : vérification, disponible, déjà pris…
class HandleStatusLine extends StatelessWidget {
  const HandleStatusLine({super.key, required this.checker});

  final HandleChecker checker;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: checker,
      builder: (context, _) {
        final (String text, Color color)? line = switch (checker.status) {
          HandleStatus.checking => (l10n.editHandleChecking, PsBrand.fieldHint),
          HandleStatus.available => (l10n.editHandleAvailable, Colors.green),
          HandleStatus.taken => (l10n.editHandleTaken, PsBrand.error),
          HandleStatus.reserved => (l10n.editHandleReserved, PsBrand.error),
          HandleStatus.invalid => (l10n.fieldHandleInvalid, PsBrand.error),
          _ => null,
        };
        if (line == null) return const SizedBox.shrink();
        return Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.only(left: 6, top: 2),
            child: Text(
              line.$1,
              style: TextStyle(fontSize: 12.5, color: line.$2),
            ),
          ),
        );
      },
    );
  }
}
