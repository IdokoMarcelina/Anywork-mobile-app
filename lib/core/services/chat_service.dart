import 'package:anywork_frontend/core/network/api_client.dart';
import 'package:anywork_frontend/core/network/api_endpoints.dart';

class ChatService {
  final ApiClient _client = ApiClient();

  /// Get all conversations for the logged-in user
  Future<Map<String, dynamic>> getConversations() async {
    return await _client.get(ApiEndpoints.conversations, requiresAuth: true);
  }

  /// Get or create a conversation with a specific user
  Future<Map<String, dynamic>> getOrCreateConversation(String userId) async {
    return await _client.post(
      ApiEndpoints.conversationWithUser(userId),
      requiresAuth: true,
    );
  }

  /// Get messages in a conversation
  Future<Map<String, dynamic>> getMessages(String conversationId) async {
    return await _client.get(
      ApiEndpoints.messages(conversationId),
      requiresAuth: true,
    );
  }

  /// Send a message via REST (guarantees persistence)
  Future<Map<String, dynamic>> sendMessageRest(
    String conversationId, {
    required String text,
    String? imageBase64,
  }) async {
    return await _client.post(
      ApiEndpoints.messages(conversationId),
      body: {
        'text': text,
        if (imageBase64 != null) 'imageBase64': imageBase64,
      },
      requiresAuth: true,
    );
  }

  /// Get unread message count
  Future<Map<String, dynamic>> getUnreadCount() async {
    return await _client.get(ApiEndpoints.unreadCount, requiresAuth: true);
  }
}
