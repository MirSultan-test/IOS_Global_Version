import 'package:intl/intl.dart';

String roundTimeToNearestInterval(String timeString, int intervalMinutes) {
  DateFormat format = DateFormat("HH:mm");
  DateTime time = format.parse(timeString);

  int minute = time.minute;
  int newMinute = (minute + intervalMinutes - 1) ~/ intervalMinutes * intervalMinutes;

  time = time.add(Duration(minutes: newMinute - minute));

  String roundedTimeString = format.format(time);
  return roundedTimeString;
}

String roundTimeDownToNearestInterval(String timeString, int intervalMinutes) {
  DateFormat format = DateFormat("HH:mm");
  DateTime time = format.parse(timeString);

  int minute = time.minute;
  int newMinute = (minute ~/ intervalMinutes) * intervalMinutes;

  time = time.add(Duration(minutes: newMinute - minute));

  String roundedTimeString = format.format(time);
  return roundedTimeString;
}

// Function to convert a time string to TimeOfDay
String parseTimeString(String time) {
  final RegExp timeRegExp = RegExp(r'^(\d{1,2}):(\d{2})$');
  final Match? match = timeRegExp.firstMatch(time);

  if (match != null) {
    int hour = int.parse(match.group(1)!);
    int minute = int.parse(match.group(2)!);

    String hhhh = ('$hour:$minute');

    return hhhh;
  } else {
    return '00:00';
  }
}

Duration calculateShiftDuration(String start, String end) {
  if (start == '00:00' || end == '00:00') {
    return Duration.zero;
  }
  DateTime startTime = DateFormat('HH:mm').parse(start);
  DateTime endTime = DateFormat('HH:mm').parse(end);

  return endTime.difference(startTime);
}

int convertMonthNameToNumber(String monthName) {
  switch (monthName.toLowerCase()) {
    case 'january':
      return 1;
    case 'february':
      return 2;
    case 'march':
      return 3;
    case 'april':
      return 4;
    case 'may':
      return 5;
    case 'june':
      return 6;
    case 'july':
      return 7;
    case 'august':
      return 8;
    case 'september':
      return 9;
    case 'october':
      return 10;
    case 'november':
      return 11;
    case 'december':
      return 12;
    default:
      throw ArgumentError('Invalid month name: $monthName');
  }
}

Duration timeDifference(String start, String end) {
  List<int> startParts = start.split(':').map(int.parse).toList();
  List<int> endParts = end.split(':').map(int.parse).toList();
  DateTime startTime = DateTime(2022, 1, 1, startParts[0], startParts[1]);
  DateTime endTime = DateTime(2022, 1, 1, endParts[0], endParts[1]);
  return endTime.difference(startTime);
}

Duration timeDifferenceDay(String start, String end) {
  List<int> startParts = start.split(':').map(int.parse).toList();
  List<int> endParts = end.split(':').map(int.parse).toList();

  DateTime startTime = DateTime(2022, 1, 1, startParts[0], startParts[1]);
  DateTime endTime = DateTime(2022, 1, 1, endParts[0], endParts[1]);

  if (endTime.isBefore(startTime) && endTime != '00:00') {
    endTime = endTime.add(Duration(days: 1));
  }

  print('Time dif : ${endTime.difference(startTime)}');

  return endTime.difference(startTime);
}

bool isSameDay(DateTime date1, DateTime date2) {
  return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
}

bool isLate(String inTime, String startTime) {
  return timeDifference(startTime, inTime).inMinutes > 0;
}

bool isEarlyDeparture(String outTime, String endTime) {
  return timeDifference(outTime, endTime).inMinutes > 0;
}