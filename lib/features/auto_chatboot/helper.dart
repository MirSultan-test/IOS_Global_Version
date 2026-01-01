import '../../utility/global_context.dart';
import 'global_state.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

String title(ModuleType module) {
  switch (module) {
    case ModuleType.attendance:
      return AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.attendanceMachineAssistant;
    case ModuleType.dot:
      return AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.dotPrinterAssistant;
    case ModuleType.thermal:
      return AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.thermalPrinterAssistant;
    case ModuleType.powerBank:
      return AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.powerBankAssistant;
    case ModuleType.faceAttendance:
      return AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.faceAttendanceAssistant;
    case ModuleType.onlinePrinter:
      return AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.onlinePrinterAssistant;
    default:
      return AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.aiAssistant;
  }
}