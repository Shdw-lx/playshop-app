import 'package:intl/intl.dart';

String formatDate(DateTime date, {required String locale}) =>
    DateFormat.yMMMd(locale).format(date.toLocal());

String formatDateTime(DateTime date, {required String locale}) =>
    DateFormat.yMMMd(locale).add_Hm().format(date.toLocal());
