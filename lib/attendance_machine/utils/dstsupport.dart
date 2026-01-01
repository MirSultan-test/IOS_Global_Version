import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/*Map<String, String> timeZoneMapping = {
  // --- UTC - Offsets ---
  "UTC-12:00": "Etc/GMT+12",
  "UTC-11:00": "Pacific/Pago_Pago",
  "UTC-10:00": "America/Adak",            // matches checkAmbiguous
  "UTC-09:00": "America/Anchorage",       // matches checkAmbiguous
  "UTC-08:00": "America/Los_Angeles",     // matches checkAmbiguous
  "UTC-07:00": "America/Denver",          // matches checkAmbiguous
  "UTC-06:00": "America/Chicago",         // matches checkAmbiguous
  "UTC-05:00": "America/New_York",        // matches checkAmbiguous
  "UTC-04:00": "America/Halifax",
  "UTC-03:30": "America/St_Johns",
  "UTC-03:00": "America/Argentina/Buenos_Aires",
  "UTC-02:00": "America/Noronha",
  "UTC-01:00": "Atlantic/Azores",
  "UTC+00:00": "Europe/London",           // matches checkAmbiguous

  // --- Europe ---
  "UTC+01:00": "Europe/Berlin",           // matches checkAmbiguous
  "UTC+02:00": "Europe/Bucharest",        // general CET+2
  "UTC+03:00": "Europe/Moscow",           // matches checkAmbiguous

  // --- Middle East ---
  "UTC+02:00-Jerusalem": "Asia/Jerusalem",// matches checkAmbiguous
  "UTC+02:00-Amman": "Asia/Amman",        // matches checkAmbiguous
  "UTC+03:30": "Asia/Tehran",             // matches checkAmbiguous
  "UTC+04:00": "Asia/Dubai",
  "UTC+04:30": "Asia/Kabul",

  // --- South Asia ---
  "UTC+05:00": "Asia/Karachi",
  "UTC+05:30": "Asia/Kolkata",
  "UTC+05:45": "Asia/Kathmandu",
  "UTC+06:00": "Asia/Dhaka",
  "UTC+06:30": "Asia/Yangon",
  "UTC+07:00": "Asia/Bangkok",
  "UTC+08:00": "Asia/Shanghai",
  "UTC+08:30": "Asia/Pyongyang",
  "UTC+08:45": "Australia/Eucla",

  // --- Australia & Pacific ---
  "UTC+09:00": "Asia/Tokyo",
  "UTC+09:30": "Australia/Adelaide",      // matches checkAmbiguous
  "UTC+10:00": "Australia/Sydney",        // matches checkAmbiguous
  "UTC+10:30": "Australia/Lord_Howe",
  "UTC+11:00": "Pacific/Noumea",
  "UTC+11:30": "Pacific/Norfolk",
  "UTC+12:00": "Pacific/Auckland",
  "UTC+12:45": "Pacific/Chatham",
  "UTC+13:00": "Pacific/Tongatapu",
  "UTC+14:00": "Pacific/Kiritimati",
};

Map<String, int> utcHexMap = {
  "UTC-12:00": 0x00,
  "UTC-11:00": 0x04,
  "UTC-10:00": 0x08,
  "UTC-09:00": 0x0C,
  "UTC-08:00": 0x10,
  "UTC-07:00": 0x14,
  "UTC-06:00": 0x18,
  "UTC-05:00": 0x1C,
  "UTC-04:00": 0x20,
  "UTC-03:30": 0x22,
  "UTC-03:00": 0x24,
  "UTC-02:00": 0x28,
  "UTC-01:00": 0x2C,
  "UTC+00:00": 0x30,
  "UTC+01:00": 0x34,
  "UTC+02:00": 0x38,
  "UTC+03:00": 0x3C,
  "UTC+03:30": 0x3E,
  "UTC+04:00": 0x40,
  "UTC+04:30": 0x42,
  "UTC+05:00": 0x44,
  "UTC+05:30": 0x46,
  "UTC+05:45": 0x47,
  "UTC+06:00": 0x48,
  "UTC+06:30": 0x4A,
  "UTC+07:00": 0x4C,
  "UTC+08:00": 0x50,
  "UTC+08:30": 0x52,
  "UTC+08:45": 0x53,
  "UTC+09:00": 0x54,
  "UTC+09:30": 0x56,
  "UTC+10:00": 0x58,
  "UTC+10:30": 0x5A,
  "UTC+11:00": 0x5C,
  "UTC+11:30": 0x5E,
  "UTC+12:00": 0x60,
  "UTC+12:45": 0x61,
  "UTC+13:00": 0x64,
  "UTC+14:00": 0x68,
};*/

Map<String, String> timeZoneMapping = {
  "Eastern Time Zone": "America/New_York",
  "Central Time Zone": "America/Chicago",
  "Mountain Time Zone": "America/Denver",
  "Pacific Time Zone": "America/Los_Angeles",
  "Alaska Time Zone": "America/Anchorage",
  "Hawaii Standard Time Zone": "Pacific/Honolulu",
};

Map<String, int> friendlyToUTCByteDst = {
  "Eastern Time Zone": 0x20, // UTC-4
  "Central Time Zone": 0x1C, // UTC-5
  "Mountain Time Zone": 0x18, // UTC-6
  "Pacific Time Zone": 0x14, // UTC-7
  "Alaska Time Zone": 0x10, // UTC-8
  "Hawaii Standard Time Zone": 0x08, // UTC-9 (HST no DST, but safe)
};

Map<int, String> utcByteToFriendlyDst = {
  0x20: "Eastern Time Zone",
  0x1C: "Central Time Zone",
  0x18: "Mountain Time Zone",
  0x14: "Pacific Time Zone",
  0x10: "Alaska Time Zone",
  0x08: "Hawaii Standard Time Zone",
};

Map<String, int> friendlyToUTCByte = {
  "Eastern Time Zone": 0x1C, // UTC-5
  "Central Time Zone": 0x18, // UTC-6
  "Mountain Time Zone": 0x14, // UTC-7
  "Pacific Time Zone": 0x10, // UTC-8
  "Alaska Time Zone": 0x0C, // UTC-9
  "Hawaii Standard Time Zone": 0x08, // UTC-10
};

Map<int, String> utcByteToFriendly = {
  0x1C: "Eastern Time Zone",
  0x18: "Central Time Zone",
  0x14: "Mountain Time Zone",
  0x10: "Pacific Time Zone",
  0x0C: "Alaska Time Zone",
  0x08: "Hawaii Standard Time Zone",
};

int getUTCByte(String friendlyName) {
  return friendlyToUTCByte[friendlyName] ?? 0x1C; // default Eastern
}

String friendlyFromUTCByte(int utcByte) {
  return utcByteToFriendly[utcByte] ?? "Eastern Time Zone";
}

String friendlyFromUTCByteDst(int utcByte) {
  return utcByteToFriendlyDst[utcByte] ?? "Eastern Time Zone";
}

int checkAmbiguous({
  required String timezone,
  required DateTime localTime,
  required int utcOffsetHours,
}) {
  if (localTime.hour != 1) return 0;

  switch (timezone) {
    // --- USA ---
    case "America/Halifax":
      if (utcOffsetHours == -3) return 1;
      if (utcOffsetHours == -4) return 2;
      break;

    case "America/New_York":
      if (utcOffsetHours == -4) return 1;
      if (utcOffsetHours == -5) return 2;
      break;
    case "America/Chicago":
      if (utcOffsetHours == -5) return 1;
      if (utcOffsetHours == -6) return 2;
      break;
    case "America/Denver":
      if (utcOffsetHours == -6) return 1;
      if (utcOffsetHours == -7) return 2;
      break;
    case "America/Los_Angeles":
      if (utcOffsetHours == -7) return 1;
      if (utcOffsetHours == -8) return 2;
      break;
    case "America/Anchorage":
      if (utcOffsetHours == -8) return 1;
      if (utcOffsetHours == -9) return 2;
      break;
    case "America/Adak":
      if (utcOffsetHours == -9) return 1;
      if (utcOffsetHours == -10) return 2;
      break;
  }

  return 0;
}

/*Future<bool> checkDSTStatus(DateTime inputDateTime, String zoneLabel) async {
  tz.initializeTimeZones();

  // Map zone label to IANA name
  final zoneName = timeZoneMapping[zoneLabel];
  if (zoneName == null) {
    print('❌ Invalid zone label: $zoneLabel');
    return false;
  }

  final location = tz.getLocation(zoneName);
  final localTime = tz.TZDateTime.from(inputDateTime, location);
  final currentOffset = localTime.timeZoneOffset.inHours;

  final isDst = checkAmbiguous(timezone: zoneName, localTime: localTime, utcOffsetHours: currentOffset) == 1
      ? true
      : false;

  print("📅 Local Time: $localTime");
  print("🕐 Offset: $currentOffset h");
  print("DST? ${isDst ? '✅ Yes' : '❌ No'}");
  //print("Ambiguous: $ambiguous");

  return isDst;
}*/

Future<bool> checkDSTStatus(DateTime inputDateTime, String zoneLabel) async {
  tz.initializeTimeZones();

  final zoneName = timeZoneMapping[zoneLabel];
  if (zoneName == null) {
    print('❌ Invalid zone label: $zoneLabel');
    return false;
  }

  final location = tz.getLocation(zoneName);
  final localTime = tz.TZDateTime.from(inputDateTime, location);

  final currentOffset = localTime.timeZoneOffset;
  final standardOffset = tz.TZDateTime(location, localTime.year, 1, 1).timeZoneOffset;

  bool isDst = currentOffset != standardOffset;

  // ✅ Ambiguous hour (1 AM) case
  if (localTime.hour == 1) {
    final ambiguous = checkAmbiguous(
      timezone: zoneName,
      localTime: localTime,
      utcOffsetHours: currentOffset.inHours,
    );

    if (ambiguous == 1) {
      isDst = true; // DST side of 1 AM
    } else if (ambiguous == 2) {
      isDst = false; // Standard side of 1 AM
    }
  }

  print("📅 Local Time: $localTime");
  print("🕐 Current Offset: ${currentOffset.inHours} h");
  print("🕐 Standard Offset: ${standardOffset.inHours} h");
  print("DST? ${isDst ? '✅ Yes' : '❌ No'}");

  return isDst;
}


String formatTimezone(String timezone) {
  RegExp regExp = RegExp(r'UTC([+-]\d{2}:\d{2})');
  Match? match = regExp.firstMatch(timezone);

  if (match != null) {
    return 'UTC${match.group(1)}';
  }

  return timezone;
}

