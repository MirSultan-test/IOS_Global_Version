import 'package:flutter/material.dart';

enum ModuleType { none, dot, thermal, attendance, powerBank, faceAttendance, onlinePrinter }

final ValueNotifier<ModuleType> currentModule = ValueNotifier<ModuleType>(ModuleType.none);

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
