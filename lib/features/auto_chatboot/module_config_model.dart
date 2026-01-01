import 'global_state.dart';

class ProductConfig {
  final String endpoint;
  final String storageKey;

  ProductConfig({required this.endpoint, required this.storageKey});
}

final Map<ModuleType, ProductConfig> productConfigs = {
  ModuleType.attendance: ProductConfig(
    endpoint: "/afterSales/attendanceMachine/chat/gpt",
    storageKey: "attendanceMachineChatHistory",
  ),
  ModuleType.dot: ProductConfig(
    endpoint: "/afterSales/dotPrinter/chat/gpt",
    storageKey: "dotPrinterChatHistory",
  ),
  ModuleType.thermal: ProductConfig(
    endpoint: "/afterSales/thermalPrinter/chat/gpt",
    storageKey: "thermalPrinterChatHistory",
  ),
  ModuleType.powerBank: ProductConfig(
    endpoint: "/afterSales/powerBank/chat/gpt",
    storageKey: "powerBankChatHistory",
  ),
  ModuleType.faceAttendance: ProductConfig(
    endpoint: "/afterSales/faceAttendance/chat/gpt",
    storageKey: "faceAttendanceChatHistory",
  ),
};
