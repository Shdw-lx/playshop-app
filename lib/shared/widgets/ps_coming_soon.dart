import 'package:flutter/widgets.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Notification bleue « bientôt disponible ».
void showComingSoon(BuildContext context) =>
    PsToast.info(context, AppLocalizations.of(context).commonComingSoon);
