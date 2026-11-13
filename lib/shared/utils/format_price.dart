import 'package:intl/intl.dart';

/// 18500 → « 18 500 FCFA » (séparateur selon la langue).
String formatFcfa(int amount, {required String locale}) =>
    '${NumberFormat.decimalPattern(locale).format(amount)} FCFA';
