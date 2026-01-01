// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:ntp/ntp.dart';
//
// class TimeProvider extends ChangeNotifier {
//   Timer? _timer;
//   Duration _ntpOffset = Duration.zero;
//   DateTime _ntpTime = DateTime.now();
//   String _currentTime = '';
//   String _currentDate = '';
//
//   String get currentTime => _currentTime;
//   String get currentDate => _currentDate;
//   DateTime get currentDateTime => _ntpTime;
//   TimeOfDay get currentTimeOfDay =>
//       TimeOfDay(hour: _ntpTime.hour, minute: _ntpTime.minute);
//
//   /// Initialize NTP time and start ticking
//   Future<void> initialize() async {
//     try {
//       final systemNow = DateTime.now();
//       final ntpNow = await NTP.now();
//
//       _ntpOffset = ntpNow.difference(systemNow);
//       print('🕓 System time: $systemNow');
//       print('🌐 NTP time   : $ntpNow');
//       print('⏱ Offset from NTP to system: ${_ntpOffset.inSeconds} seconds');
//     } catch (e) {
//       debugPrint('⚠️ NTP fetch failed: $e');
//       _ntpOffset = Duration.zero;
//     }
//
//     _updateCurrentTime();
//     _startTimer();
//   }
//
//   void setCustomTime(DateTime newTime) {
//     final systemNow = DateTime.now();
//     _ntpOffset = newTime.difference(systemNow);
//     _updateCurrentTime();
//     notifyListeners();
//   }
//
//   /// Calculate and update formatted strings
//   void _updateCurrentTime() {
//     _ntpTime = DateTime.now().add(_ntpOffset);
//     _currentTime = DateFormat('HH : mm : ss').format(_ntpTime);
//     _currentDate = DateFormat('d MMMM y, EEEE').format(_ntpTime);
//   }
//
//   /// Start a timer to refresh every second based on system time + offset
//   void _startTimer() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (_) {
//       _updateCurrentTime();
//       notifyListeners();
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ntp/ntp.dart';

import '../../../utility/local_storage/local_data.dart';

class TimeProvider extends ChangeNotifier {
  Timer? _timer;
  Duration _ntpOffset = Duration.zero;
  DateTime _ntpTime = DateTime.now();
  String _currentTime = '';
  String _currentDate = '';
  String _locale = LocalData.languageCode.split('-').first;

  String get localeCode =>_locale;
  String get currentTime => _currentTime;
  String get currentDate => _currentDate;
  DateTime get currentDateTime => _ntpTime;
  TimeOfDay get currentTimeOfDay =>
      TimeOfDay(hour: _ntpTime.hour, minute: _ntpTime.minute);

  /// Initialize NTP time and start ticking
  Future<void> initialize() async {
    try {
      final systemNow = DateTime.now();
      final ntpNow = await NTP.now();

      _ntpOffset = ntpNow.difference(systemNow);
      debugPrint('🕓 System time: $systemNow');
      debugPrint('🌐 NTP time   : $ntpNow');
      debugPrint('⏱ Offset from NTP to system: ${_ntpOffset.inSeconds} seconds');
    } catch (e) {
      debugPrint('⚠️ NTP fetch failed: $e');
      _ntpOffset = Duration.zero;
    }

    _updateCurrentTime();
    _startTimer();
  }

  void setCustomTime(DateTime newTime) {
    final systemNow = DateTime.now();
    _ntpOffset = newTime.difference(systemNow);
    _updateCurrentTime();
    notifyListeners();
  }

  /// Set locale dynamically
  void setLocale(String localeCode) {
    _locale = localeCode;
    _updateCurrentTime();
    notifyListeners();
  }

  /// Calculate and update formatted strings
  void _updateCurrentTime() {
    _ntpTime = DateTime.now().add(_ntpOffset);
    _currentTime = DateFormat('HH : mm : ss', _locale).format(_ntpTime);
    _currentDate = DateFormat('d MMMM y, EEEE', _locale).format(_ntpTime);
  }

  /// Start a timer to refresh every second based on system time + offset
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCurrentTime();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

