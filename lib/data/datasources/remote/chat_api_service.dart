// File: lib/data/datasources/remote/chat_api_service.dart
import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../models/conversation.dart';
import '../../models/chat_message.dart';
import '../../models/user.dart'; // Giả sử BackendApiResponse ở đây

class ChatApiService {
  static const String _ipAddress = "192.168.0.38"; // IP backend chat của bạn
  static const String _chatHttpPort = "8086"; // Port cho API tạo/lấy conversation, lấy messages
  static const String _sendMessagePort = "8080"; // Port cho API gửi message

  static const String _conversationBaseUrl = 'http://$_ipAddress:$_chatHttpPort/api/v1/chat/conversations';
  static const String _messagesBaseUrl = 'http://$_ipAddress:$_chatHttpPort/api/v1/chat/messages';
  static const String _sendMessageUrl = 'http://$_ipAddress:$_sendMessagePort/api/v1/chat/sendMessage';


  Future<Map<String, String>> _getAuthenticatedHeaders(String token) async {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    };
  }

  String _parseErrorMessage(String responseBody, String defaultMessage) {
    try {
      final Map<String, dynamic> jsonError = jsonDecode(responseBody);
      return jsonError['message'] as String? ?? jsonError['error'] as String? ?? defaultMessage;
    } catch (e) {
      // Nếu không parse được JSON error, trả về body hoặc default message
      if (responseBody.isNotEmpty) return responseBody;
      return defaultMessage;
    }
  }

  // API: Tạo hoặc lấy cuộc trò chuyện (dựa trên ảnh POST tới /conversations?participant1Id=...&participant2Id=...)
  Future<Conversation> createOrGetConversation(String token, String participant1Id, String participant2Id, String currentUserId) async {
    final queryParameters = {
      'participant1Id': participant1Id,
      'participant2Id': participant2Id,
    };
    final uri = Uri.parse(_conversationBaseUrl).replace(queryParameters: queryParameters);
    print('ChatApiService: Gọi API Tạo/Lấy Cuộc Trò Chuyện - POST $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.post(uri, headers: headers).timeout(const Duration(seconds: 30));
      final responseBodyString = utf8.decode(response.bodyBytes);
      print('ChatApiService: Create/Get Conversation Response - Status: ${response.statusCode}, Body: $responseBodyString');

      if (response.statusCode == 200 || response.statusCode == 201) { // 200 OK (nếu đã tồn tại) hoặc 201 Created (nếu mới tạo)
        if (responseBodyString.isEmpty) {
          print('ChatApiService: Lỗi - Response body rỗng khi tạo/lấy cuộc trò chuyện.');
          throw Exception('Response body rỗng từ server.');
        }
        final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
        // API nên trả về toàn bộ object Conversation
        return Conversation.fromJson(jsonResponse, currentUserId);
      } else {
        final errorMessage = _parseErrorMessage(responseBodyString, 'Không thể tạo/lấy cuộc trò chuyện (Mã: ${response.statusCode})');
        print('ChatApiService: Lỗi tạo/lấy cuộc trò chuyện - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      print('ChatApiService: Lỗi Timeout khi tạo/lấy cuộc trò chuyện.');
      throw Exception('Hết thời gian chờ khi tạo/lấy cuộc trò chuyện.');
    } on SocketException {
      print('ChatApiService: Lỗi SocketException khi tạo/lấy cuộc trò chuyện.');
      throw Exception('Lỗi kết nối mạng khi tạo/lấy cuộc trò chuyện.');
    } catch (e) {
      print('ChatApiService: Lỗi không mong muốn khi tạo/lấy cuộc trò chuyện: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn: $e');
    }
  }

  // API: Gửi tin nhắn
  Future<ChatMessage> sendMessage(String token, String conversationId, String senderId, String content, String currentUserId) async {
    final uri = Uri.parse(_sendMessageUrl);
    print('ChatApiService: Gọi API Gửi Tin Nhắn - POST $uri');
    final int parsedConversationId;
    try {
      parsedConversationId = int.parse(conversationId);
    } catch (e) {
      print('ChatApiService: Lỗi parse conversationId thành int: "$conversationId"');
      throw FormatException("Conversation ID không hợp lệ: $conversationId");
    }

    final requestBody = {
      'conversationId': parsedConversationId,
      'senderId': senderId,
      'content': content,
    };
    print('ChatApiService: Send Message Request Body: ${jsonEncode(requestBody)}');
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('ChatApiService: Send Message Response - Status: ${response.statusCode}, Body: $responseBodyString');

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseBodyString.isEmpty) {
          print('ChatApiService: Lỗi - Response body rỗng khi gửi tin nhắn.');
          throw Exception('Response body rỗng từ server.');
        }
        final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
        return ChatMessage.fromJson(jsonResponse, currentUserId);
      } else {
        final errorMessage = _parseErrorMessage(responseBodyString, 'Không thể gửi tin nhắn (Mã: ${response.statusCode})');
        print('ChatApiService: Lỗi gửi tin nhắn - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      print('ChatApiService: Lỗi Timeout khi gửi tin nhắn.');
      throw Exception('Hết thời gian chờ khi gửi tin nhắn.');
    } on SocketException {
      print('ChatApiService: Lỗi SocketException khi gửi tin nhắn.');
      throw Exception('Lỗi kết nối mạng khi gửi tin nhắn.');
    } catch (e) {
      print('ChatApiService: Lỗi không mong muốn khi gửi tin nhắn: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn: $e');
    }
  }

  // API: Lấy lịch sử tin nhắn cho một cuộc trò chuyện
  Future<List<ChatMessage>> getConversationMessages(String token, String conversationId, String currentUserId) async {
    final uri = Uri.parse('$_messagesBaseUrl/conversation/$conversationId'); // Endpoint giả định
    print('ChatApiService: Gọi API Lấy Lịch Sử Tin Nhắn cho Conversation ID $conversationId - GET $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));
      final responseBodyString = utf8.decode(response.bodyBytes);
      print('ChatApiService: Get Messages Response - Status: ${response.statusCode}, Body (first 200 chars): ${responseBodyString.substring(0, responseBodyString.length > 200 ? 200 : responseBodyString.length)}');


      if (response.statusCode == 200) {
        if (responseBodyString.isEmpty) {
          print('ChatApiService: Response body rỗng khi lấy lịch sử tin nhắn, trả về danh sách trống.');
          return [];
        }
        // Backend có thể trả về một object JSON chứa list (ví dụ: {"result": [...]}) hoặc trực tiếp một list JSON
        final decodedResponse = jsonDecode(responseBodyString);
        List<dynamic> jsonList;
        if (decodedResponse is List) {
          jsonList = decodedResponse;
        } else if (decodedResponse is Map<String, dynamic> && decodedResponse.containsKey('result') && decodedResponse['result'] is List) {
          jsonList = decodedResponse['result'];
        } else if (decodedResponse is Map<String, dynamic> && decodedResponse.containsKey('content') && decodedResponse['content'] is List) { // Hỗ trợ cấu trúc Spring Pageable
          jsonList = decodedResponse['content'];
        }
        else {
          print('ChatApiService: Cấu trúc JSON không mong đợi cho danh sách tin nhắn.');
          throw Exception('Cấu trúc response không mong đợi cho danh sách tin nhắn.');
        }
        return jsonList.map((jsonMsg) => ChatMessage.fromJson(jsonMsg as Map<String, dynamic>, currentUserId)).toList();
      } else {
        final errorMessage = _parseErrorMessage(responseBodyString, 'Không thể lấy lịch sử tin nhắn (Mã: ${response.statusCode})');
        print('ChatApiService: Lỗi lấy lịch sử tin nhắn - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      print('ChatApiService: Lỗi Timeout khi lấy lịch sử tin nhắn.');
      throw Exception('Hết thời gian chờ khi lấy lịch sử tin nhắn.');
    } on SocketException {
      print('ChatApiService: Lỗi SocketException khi lấy lịch sử tin nhắn.');
      throw Exception('Lỗi kết nối mạng khi lấy lịch sử tin nhắn.');
    } catch (e) {
      print('ChatApiService: Lỗi không mong muốn khi lấy lịch sử tin nhắn: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn: $e');
    }
  }

  // API: Lấy danh sách các cuộc trò chuyện của người dùng
  Future<List<Conversation>> getUserConversations(String token, String userId) async {
    final uri = Uri.parse('$_conversationBaseUrl/user/$userId'); // Endpoint giả định
    print('ChatApiService: Gọi API Lấy Danh Sách Cuộc Trò Chuyện cho User ID $userId - GET $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));
      final responseBodyString = utf8.decode(response.bodyBytes);
      print('ChatApiService: Get Conversations Response - Status: ${response.statusCode}, Body (first 200 chars): ${responseBodyString.substring(0, responseBodyString.length > 200 ? 200 : responseBodyString.length)}');


      if (response.statusCode == 200) {
        if (responseBodyString.isEmpty) {
          print('ChatApiService: Response body rỗng khi lấy danh sách cuộc trò chuyện, trả về danh sách trống.');
          return [];
        }
        // Tương tự như getConversationMessages, xử lý cả trường hợp trả về list trực tiếp hoặc object chứa list
        final decodedResponse = jsonDecode(responseBodyString);
        List<dynamic> jsonList;
        if (decodedResponse is List) {
          jsonList = decodedResponse;
        } else if (decodedResponse is Map<String, dynamic> && decodedResponse.containsKey('result') && decodedResponse['result'] is List) {
          jsonList = decodedResponse['result'];
        } else if (decodedResponse is Map<String, dynamic> && decodedResponse.containsKey('content') && decodedResponse['content'] is List) { // Hỗ trợ cấu trúc Spring Pageable
          jsonList = decodedResponse['content'];
        }
        else {
          print('ChatApiService: Cấu trúc JSON không mong đợi cho danh sách cuộc trò chuyện.');
          throw Exception('Cấu trúc response không mong đợi cho danh sách cuộc trò chuyện.');
        }
        return jsonList.map((jsonConv) => Conversation.fromJson(jsonConv as Map<String, dynamic>, userId)).toList();
      } else {
        final errorMessage = _parseErrorMessage(responseBodyString, 'Không thể lấy danh sách cuộc trò chuyện (Mã: ${response.statusCode})');
        print('ChatApiService: Lỗi lấy danh sách cuộc trò chuyện - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      print('ChatApiService: Lỗi Timeout khi lấy danh sách cuộc trò chuyện.');
      throw Exception('Hết thời gian chờ khi lấy danh sách cuộc trò chuyện.');
    } on SocketException {
      print('ChatApiService: Lỗi SocketException khi lấy danh sách cuộc trò chuyện.');
      throw Exception('Lỗi kết nối mạng khi lấy danh sách cuộc trò chuyện.');
    } catch (e) {
      print('ChatApiService: Lỗi không mong muốn khi lấy danh sách cuộc trò chuyện: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn: $e');
    }
  }
}