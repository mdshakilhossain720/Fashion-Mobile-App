import 'package:intl/intl.dart';

final _bdt = NumberFormat('#,##0', 'en_US');
final _date = DateFormat('d MMM yyyy');
final _dateTime = DateFormat('d MMM yyyy, h:mm a');

/// Formats a whole-taka amount, e.g. `৳1,490`.
String formatBdt(num amount) => '৳${_bdt.format(amount)}';

String formatDate(DateTime date) => _date.format(date);

String formatDateTime(DateTime date) => _dateTime.format(date);

String formatCount(int count) =>
    count >= 1000 ? '${(count / 1000).toStringAsFixed(1)}k' : '$count';

String twoDigits(int n) => n.toString().padLeft(2, '0');
