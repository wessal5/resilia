import 'package:intl/intl.dart';

String dateToYMD(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
String formatDisplay(DateTime d) => DateFormat('dd/MM/yyyy').format(d);
DateTime startOfWeek(DateTime day) {
  final monday = day.subtract(Duration(days: day.weekday - 1));
  return DateTime(monday.year, monday.month, monday.day);
}

