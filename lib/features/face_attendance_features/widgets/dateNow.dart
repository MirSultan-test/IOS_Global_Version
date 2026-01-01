class DateNow {
  static String getWeekRangeString() {
    final now = DateTime.now();


    final startDay = now.day.toString().padLeft(2,'0');
    final endDay = (now.add(Duration(days: 6))).day.toString().padLeft(2,"0");


    return '$startDay to $endDay ';
  }

  static String _monthName(int month) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month];
  }
}
