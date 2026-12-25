import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final _timeFormat = DateFormat('HH:mm');
  static final _shortDateTime = DateFormat('MMM d, HH:mm');
  static final _shortDate = DateFormat('MMM d, yyyy');

  static String time(DateTime dt) => _timeFormat.format(dt);
  static String shortDateTime(DateTime dt) => _shortDateTime.format(dt);
  static String shortDate(DateTime dt) => _shortDate.format(dt);

  static String parseTime(String iso) {
    final parsed = DateTime.tryParse(iso);
    return parsed != null ? time(parsed) : iso;
  }

  static String parseShortDateTime(String iso) {
    final parsed = DateTime.tryParse(iso);
    return parsed != null ? shortDateTime(parsed) : iso;
  }
}
