import 'package:ntp/ntp.dart';
import 'package:intl/intl.dart';

class NTPTime {
  /// Fetches the current accurate network time
  static Future<DateTime> getNetworkTime() async {
    return await NTP.now();
  }

  /// Returns the current time as a formatted string (e.g., '14:23:05')
  static Future<String> getCurrentTime({String format = 'HH:mm:ss'}) async {
    final now = await getNetworkTime();
    return DateFormat(format).format(now);
  }

  /// Returns today's date as a formatted string (e.g., '2025-05-20')
  static Future<String> getTodayDate({String format = 'yyyy-MM-dd'}) async {
    final now = await getNetworkTime();
    return DateFormat(format).format(now);
  }

  /// Returns today's year (e.g., 2025)
  static Future<int> getTodayYear() async {
    final now = await getNetworkTime();
    return now.year;
  }

  /// Returns today's month (1-12)
  static Future<int> getTodayMonth() async {
    final now = await getNetworkTime();
    return now.month;
  }

  /// Returns today's day (1-31)
  static Future<int> getTodayDay() async {
    final now = await getNetworkTime();
    return now.day;
  }

  /// Returns the weekday (1=Monday, 7=Sunday)
  static Future<int> getTodayWeekday() async {
    final now = await getNetworkTime();
    return now.weekday;
  }

  /// Returns the ISO week number of the year
  static Future<int> getWeekOfYear() async {
    final now = await getNetworkTime();
    return int.parse(DateFormat('w').format(now));
  }

  /// Returns the full DateTime object from NTP
  static Future<DateTime> getFullDateTime() async {
    return await getNetworkTime();
  }
}
