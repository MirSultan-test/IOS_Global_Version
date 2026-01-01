import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'auto_chat_model.dart';
import 'global_state.dart';
import 'module_config_model.dart';

class ChatRepository {
  static const String baseUrl = "https://grozziie.zjweiting.com:8035/tht";

  Future<List<ChatMessage>> loadHistory(ModuleType type) async {
    final prefs = await SharedPreferences.getInstance();
    final key = productConfigs[type]!.storageKey;

    final data = prefs.getString(key);
    if (data == null) return [];

    final List decoded = jsonDecode(data);
    return decoded.map((e) => ChatMessage.fromJson(e)).toList();
  }

  Future<void> saveHistory(ModuleType type, List<ChatMessage> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final key = productConfigs[type]!.storageKey;

    prefs.setString(key, jsonEncode(messages.map((e) => e.toJson()).toList()));
  }

  Future<ChatMessage?> sendMessage(ModuleType type, String userMessage) async {
    final history = await loadHistory(type);

    // Add user's new message
    history.add(ChatMessage(role: "user", content: userMessage));

    final endpoint = productConfigs[type]!.endpoint;

    final response = await http.post(
      Uri.parse(baseUrl + endpoint),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "messages": history.map((e) => e.toJson()).toList(),
      }),
    );

    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body);
    final reply = data["answer"] ?? data["content"] ?? "";

    // Add assistant reply
    final assistantMsg = ChatMessage(role: "assistant", content: reply.toString());
    history.add(assistantMsg);

    // Save conversation
    await saveHistory(type, history);

    return assistantMsg;
  }
}
