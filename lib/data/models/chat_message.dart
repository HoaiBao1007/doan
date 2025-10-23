// File: lib/data/models/chat_message.dart
import 'package:intl/intl.dart';

enum MessageStatus { sent, delivered, read, sending, failed }

class ChatMessage {
  final String? id; // Có thể là null nếu đang gửi hoặc chưa có ID từ server
  final String conversationId;
  final String senderId;
  final String? receiverId; // Backend có thể tự xử lý dựa trên conversationId và senderId
  final String content;
  final DateTime timestamp;
  bool isRead; // Trạng thái đã đọc (của người nhận tin nhắn này)
  MessageStatus status; // Trạng thái gửi của tin nhắn này (từ phía người gửi)
  final bool isMe; // Tin nhắn này có phải của user hiện tại không

  ChatMessage({
    this.id,
    required this.conversationId,
    required this.senderId,
    this.receiverId,
    required this.content,
    required this.timestamp,
    this.isRead = false,
    this.status = MessageStatus.sent, // Mặc định là đã gửi (nếu từ server)
    required this.isMe,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, String currentUserId) {
    String parsedSenderId = json['senderId']?.toString() ?? '';
    DateTime parsedTimestamp;
    try {
      if (json['timestamp'] != null) {
        parsedTimestamp = DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now();
      } else if (json['createdAt'] != null) {
        parsedTimestamp = DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now();
      } else {
        parsedTimestamp = DateTime.now(); // Fallback cuối cùng
      }
    } catch (e) {
      print("Error parsing timestamp: $e");
      parsedTimestamp = DateTime.now();
    }

    // Xử lý status từ JSON, mặc định là sent nếu không hợp lệ
    MessageStatus parsedStatus = MessageStatus.sent;
    try {
      final statusString = json['status']?.toString()?.toLowerCase();
      if (statusString != null) {
        parsedStatus = MessageStatus.values.firstWhere(
              (e) => e.toString().split('.').last.toLowerCase() == statusString,
          orElse: () => MessageStatus.sent,
        );
      }
    } catch (e) {
      print("Error parsing status: $e");
    }

    return ChatMessage(
      id: json['id']?.toString(),
      conversationId: json['conversationId']?.toString() ?? '',
      senderId: parsedSenderId,
      receiverId: json['receiverId']?.toString(),
      content: json['content'] as String? ?? '',
      timestamp: parsedTimestamp,
      isRead: json['isRead'] as bool? ?? json['read'] as bool? ?? false,
      status: parsedStatus,
      isMe: parsedSenderId == currentUserId,
    );
  }

  // Dùng để gửi tin nhắn lên server (không bao gồm id, timestamp, isMe, status)
  Map<String, dynamic> toJsonForSend() {
    return {
      'conversationId': conversationId,
      'senderId': senderId,
      'receiverId': receiverId, // Thêm receiverId nếu backend yêu cầu
      'content': content,
    };
  }

  String get formattedTimestamp {
    try {
      final now = DateTime.now();
      if (timestamp.year == now.year &&
          timestamp.month == now.month &&
          timestamp.day == now.day) {
        return DateFormat('HH:mm', 'vi_VN').format(timestamp);
      }
      return DateFormat('dd/MM HH:mm', 'vi_VN').format(timestamp);
    } catch (e) {
      print("Error formatting timestamp: $e");
      return '';
    }
  }

  // Thêm copyWith để hỗ trợ cập nhật trạng thái tin nhắn
  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? receiverId,
    String? content,
    DateTime? timestamp,
    bool? isRead,
    MessageStatus? status,
    bool? isMe,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
      isMe: isMe ?? this.isMe,
    );
  }
}