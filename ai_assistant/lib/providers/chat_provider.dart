import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/message.dart';
import '../services/api_service.dart';

class ChatProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final Box<Message> _box = Hive.box<Message>('messages');
  bool _isTyping = false;

  List<Message> get messages => _box.values.toList();
  bool get isTyping => _isTyping;

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message
    final userMsg = Message(
      text: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    await _box.add(userMsg);
    _isTyping = true;
    notifyListeners();

    try {
      final aiResponse = await _apiService.sendMessage(text);

      // Add empty AI message first
      final aiMsg = Message(text: "", isUser: false, timestamp: DateTime.now());
      final key = await _box.add(aiMsg); // ✅ key returned by Hive
      notifyListeners();

      // Stream response character by character
      String currentText = "";
      for (int i = 0; i < aiResponse.length; i++) {
        await Future.delayed(const Duration(milliseconds: 30));
        currentText += aiResponse[i];
        _box.put(key, Message( // ✅ use put(key, value)
          text: currentText,
          isUser: false,
          timestamp: DateTime.now(),
        ));
        notifyListeners();
      }
    } catch (e) {
      await _box.add(Message(
        text: "Error: $e",
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }

  // 🔹 Clear chat history with confirmation
  Future<void> clearMessages(BuildContext context) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Clear Chat"),
        content: const Text("Are you sure you want to delete all messages?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text("Clear"),
          ),
        ],
      ),
    );

    if (shouldClear == true) {
      await _box.clear();
      notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Chat history cleared")),
      );
    }
  }
}
