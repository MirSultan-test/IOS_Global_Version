import 'package:flutter/material.dart';
import '../../utility/global_context.dart';
import 'auto_chat_model.dart';
import 'chat_repository.dart';
import 'global_state.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'helper.dart';

class AutoChatProvider extends ChangeNotifier {
  final ChatRepository _repo = ChatRepository();
  final Map<ModuleType, List<ChatMessage>> _moduleMessages = {};
  final Map<ModuleType, bool> _isLoading = {};

  List<ChatMessage> getMessages(ModuleType type) => _moduleMessages[type] ?? [];
  bool isLoading(ModuleType type) => _isLoading[type] ?? false;

  Future<void> load(ModuleType type) async {
    _moduleMessages[type] = await _repo.loadHistory(type);

    if (_moduleMessages[type]!.isEmpty) {
      _moduleMessages[type]!.add(ChatMessage(
          role: "assistant",
          content:
              "${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.hiBoss} ${title(type)}. ${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.assistantHowCanHelp}"));
    }

    notifyListeners();
  }

  Future<void> sendMessage(ModuleType type, String text) async {
    _moduleMessages[type] ??= [];
    _moduleMessages[type]!.add(ChatMessage(role: "user", content: text));

    // Add typing placeholder
    final typingMsg = ChatMessage(role: "assistant", content: "Typing...");
    _moduleMessages[type]!.add(typingMsg);
    _isLoading[type] = true;
    notifyListeners();

    // Call API
    final reply = await _repo.sendMessage(type, text);

    if (reply != null) {
      final index = _moduleMessages[type]!.indexOf(typingMsg);
      if (index != -1) {
        _moduleMessages[type]![index] = reply;
      }
    } else {
      final index = _moduleMessages[type]!.indexOf(typingMsg);
      if (index != -1) {
        _moduleMessages[type]![index] = ChatMessage(
            role: "assistant",
            content: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.transferFailedStep);
      }
    }

    _isLoading[type] = false;
    notifyListeners();
  }
}
