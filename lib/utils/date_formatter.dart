import 'package:intl/intl.dart';

abstract final class DateFormatter {
  static String dayDate(DateTime date) =>
      DateFormat('EEEE, MMM d').format(date);
  static String shortDay(DateTime date) => DateFormat('EEE').format(date);
  static String time(DateTime date) => DateFormat('h:mm a').format(date);
  static String hour(DateTime date) => DateFormat('ha').format(date);
  static String updated(DateTime date) => DateFormat('h:mm a').format(date);
}
