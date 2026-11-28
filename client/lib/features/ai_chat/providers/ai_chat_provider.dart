import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:client/core/errors/app_exception.dart';
import 'package:client/features/ai_chat/models/chat_message.dart';
import 'package:client/features/ai_chat/services/ai_chat_service.dart';

/// Suggested prompts shown when the conversation is empty.
const List<String> kSuggestedPrompts = [
  "Add 'Review budget' as a high priority task.",
  'Show my pending tasks.',
  'Plan my day.',
  'What tasks are overdue?',
  "Mark 'Review budget' as completed.",
  "Delete the task called 'Review budget'.",
];

/// AI chat state and business logic.
class AiChatProvider extends ChangeNotifier {
  AiChatProvider({required this.aiChatService});

  final AiChatService aiChatService;

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;
  ChatMessage? _lastUserMessage;
  String _conversationId = _newConversationId();

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  String? get error => _error;
  ChatMessage? get lastUserMessage => _lastUserMessage;
  List<String> get suggestedPrompts => kSuggestedPrompts;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _error = message;
    notifyListeners();
  }

  /// Sends a user message and streams/appends the AI response.
  Future<void> sendMessage(String text) async {
    text = text.trim();
    if (text.isEmpty) return;

    final userMessage = ChatMessage.user(text);
    _lastUserMessage = userMessage;
    _messages.add(userMessage);
    _setLoading(true);
    _setError(null);
    notifyListeners();

    try {
      final reply = await aiChatService.sendMessage(
        text,
        conversationId: _conversationId,
      );
      _messages.add(ChatMessage.ai(reply));
    } on AppException catch (e) {
      _setError(e.message);
      _messages.add(
        ChatMessage.error('Sorry, I could not process that. ${e.message}'),
      );
    } catch (_) {
      _setError('Failed to get a response from the AI assistant.');
      _messages.add(
        ChatMessage.error('Sorry, something went wrong. Please try again.'),
      );
    } finally {
      _setLoading(false);
    }
  }

  /// Retries the last failed user message.
  Future<void> retry() async {
    final last = _lastUserMessage;
    if (last == null) return;
    _messages.removeWhere((m) => m.isError);
    await sendMessage(last.text);
  }

  /// Clears the conversation.
  void clearConversation() {
    _messages.clear();
    _error = null;
    _lastUserMessage = null;
    _conversationId = _newConversationId();
    notifyListeners();
  }

  /// Adds a system/info message to the conversation.
  void addInfoMessage(String text) {
    _messages.add(ChatMessage.ai(text));
    notifyListeners();
  }

  static String _newConversationId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
