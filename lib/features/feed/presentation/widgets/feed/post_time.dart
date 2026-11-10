import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';

/// « à l'instant », « il y a 5 min »… puis la date au-delà d'une semaine.
String postTimeAgo(BuildContext context, DateTime date) {
  final l10n = AppLocalizations.of(context);
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return l10n.postJustNow;
  if (diff.inMinutes < 60) return l10n.postMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l10n.postHoursAgo(diff.inHours);
  if (diff.inDays < 7) return l10n.postDaysAgo(diff.inDays);
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).format(date);
}
