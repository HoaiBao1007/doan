import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../data/models/conversation.dart';
import '../../data/models/chat_message.dart';
import '../../data/datasources/remote/chat_api_service.dart';

class ChatRepository {
  final ChatApiService chatApiService;

  ChatRepository({required this.chatApiService});

  Future<List<Conversation>> getUserConversations(String token, String userId) async {
    final response = await chatApiService.getUserConversations(token, userId);
    return response; // Trả về trực tiếp danh sách Conversation từ ChatApiService
  }

  Future<List<ChatMessage>> getConversationMessages(String token, String conversationId, String userId) async {
    final response = await chatApiService.getConversationMessages(token, conversationId, userId);
    return response; // Trả về trực tiếp danh sách ChatMessage từ ChatApiService
  }

  Future<ChatMessage> sendMessage(String token, String conversationId, String senderId, String content, String receiverId) async {
    final response = await chatApiService.sendMessage(token, conversationId, senderId, content, senderId);
    return response; // Trả về trực tiếp ChatMessage từ ChatApiService
  }

  Future<Conversation> createOrGetConversation(String token, String currentUserId, String otherUserId, String initiatorId) async {
    try {
      final response = await chatApiService.createOrGetConversation(token, currentUserId, otherUserId, currentUserId);
      return response; // Trả về trực tiếp Conversation từ ChatApiService
    } catch (e) {
      print("ChatRepository: Error in createOrGetConversation: $e");
      return Conversation(
        id: 'conv_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Chat with $otherUserId',
        unreadCount: 0,
        participantIds: [currentUserId, otherUserId],
      );
    }
  }
}