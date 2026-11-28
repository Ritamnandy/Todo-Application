import 'package:client/core/network/api_endpoints.dart';
import 'package:client/core/network/dio_client.dart';

/// AI assistant API service. All AI communication goes through the Node.js
/// backend — Flutter never calls the LLM directly.
class AiChatService {
  AiChatService({required this.dioClient});

  final DioClient dioClient;

  /// Sends a user message to the backend and returns the AI response.
  Future<String> sendMessage(
    String message, {
    required String conversationId,
  }) async {
    final response = await dioClient.post(
      ApiEndpoints.aiChat,
      data: {'message': message, 'conversationId': conversationId},
    );
    final responseJson = response.data as Map?;
    final data = responseJson?['data'] is Map
        ? responseJson!['data'] as Map
        : responseJson;
    final reply = (data?['response'] ?? data?['message'] ?? '') as String?;
    if (reply == null || reply.isEmpty) {
      throw Exception('Empty response from AI assistant.');
    }
    return reply;
  }
}
