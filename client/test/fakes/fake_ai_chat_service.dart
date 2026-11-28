import 'package:client/core/network/dio_client.dart';
import 'package:client/features/ai_chat/services/ai_chat_service.dart';

/// Fake implementation of [AiChatService] for unit tests.
class FakeAiChatService extends AiChatService {
  FakeAiChatService()
    : super(dioClient: DioClient(baseUrl: 'http://test.local'));

  String Function(String)? onSend;
  bool throwOnSend = false;
  Exception? exception;

  int sendCallCount = 0;
  String? lastMessage;
  String? lastConversationId;

  @override
  Future<String> sendMessage(
    String message, {
    required String conversationId,
  }) async {
    sendCallCount++;
    lastMessage = message;
    lastConversationId = conversationId;
    if (throwOnSend) {
      throw exception ?? Exception('AI error');
    }
    return onSend != null ? onSend!(message) : 'AI echo: $message';
  }
}
