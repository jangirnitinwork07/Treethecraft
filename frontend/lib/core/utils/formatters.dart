import 'package:intl/intl.dart';

final NumberFormat _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final DateFormat _dateTime = DateFormat('d MMM yyyy, h:mm a');
final DateFormat _date = DateFormat('d MMM yyyy');

/// 125000 -> ₹1,25,000 (Indian digit grouping).
String formatInr(num amount) => _inr.format(amount);

String formatDateTime(DateTime dt) => _dateTime.format(dt.toLocal());

String formatDate(DateTime dt) => _date.format(dt.toLocal());

/// "in_progress" -> "In progress"
String humanize(String value) {
  if (value.isEmpty) return value;
  final text = value.replaceAll('_', ' ');
  return text[0].toUpperCase() + text.substring(1);
}

/// Short, readable order reference shown to buyers (last 8 chars of the id).
String shortId(String id) => id.length <= 8 ? id.toUpperCase() : id.substring(id.length - 8).toUpperCase();
