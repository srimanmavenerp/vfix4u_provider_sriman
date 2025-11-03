import 'package:intl/intl.dart';

class DateConverter {
  static String dateMonthYearTimeTwentyFourFormat(DateTime date) {
    // This will show time in 24-hour format, e.g., 31 May 2025, 17:45
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }

  static DateTime isoUtcStringToLocalDate(String date) {
    return DateTime.parse(date).toLocal();
  }
}