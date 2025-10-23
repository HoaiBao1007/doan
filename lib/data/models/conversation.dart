// File: lib/data/models/conversation.dart
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'user.dart'; // Để lấy UserProfile nếu API trả về participant objects

class Conversation {
  final String id;
  final String name; // Tên của người tham gia khác hoặc tên nhóm
  final String? avatarUrl; // Avatar của người tham gia khác hoặc nhóm
  final String? lastMessageContent;
  final DateTime? lastMessageTimestamp;
  final int unreadCount;
  final List<String> participantIds; // Danh sách ID của những người tham gia
  // Tùy chọn: Có thể thêm List<UserProfile> participants nếu API trả về thông tin chi tiết
  final List<UserProfileShort> participantsInfo; // Để lưu thông tin rút gọn của người tham gia


  Conversation({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.lastMessageContent,
    this.lastMessageTimestamp,
    required this.unreadCount,
    required this.participantIds,
    this.participantsInfo = const [], // Khởi tạo rỗng
  });

  factory Conversation.fromJson(Map<String, dynamic> json, String currentUserId) {
    List<String> pIds = (json['participantIds'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .where((id) => id.isNotEmpty) // Lọc bỏ ID rỗng nếu có
        .toList() ?? [];

    // Xử lý thông tin người tham gia để xác định tên và avatar
    String conversationName = json['name'] as String? ?? "Cuộc trò chuyện"; // Tên mặc định nếu là nhóm hoặc API không cung cấp
    String? conversationAvatarUrl = json['avatarUrl'] as String?;
    List<UserProfileShort> participantsInfoList = [];


    if (json['participants'] is List) {
      final participantsList = json['participants'] as List<dynamic>;
      participantsInfoList = participantsList
          .map((p) => UserProfileShort.fromJson(p as Map<String, dynamic>))
          .toList();

      if (pIds.length == 2) { // Cuộc trò chuyện 1-1
        final otherParticipantInfo = participantsInfoList.firstWhere(
              (p) => p.id != currentUserId,
          orElse: () => UserProfileShort(id: '', username: 'Người lạ', name: 'Người lạ'), // fallback
        );
        conversationName = otherParticipantInfo.displayName;
        conversationAvatarUrl = otherParticipantInfo.avatarUrl;
      } else if (json['name'] != null) { // Cuộc trò chuyện nhóm có tên
        conversationName = json['name'];
        // conversationAvatarUrl = json['groupAvatarUrl']; // Nếu có avatar nhóm riêng
      }
    } else if (pIds.length == 2) {
      // Nếu không có 'participants' object, nhưng có participantIds và là chat 1-1
      // Backend nên cung cấp thông tin người tham gia để hiển thị tên/avatar chính xác.
      // Ở đây, chúng ta không thể xác định tên/avatar của người kia một cách đáng tin cậy.
      // conversationName = "Người dùng ẩn"; // Hoặc lấy từ một nguồn khác nếu có thể
    }


    DateTime? lastMsgTimestamp;
    if (json['lastMessage']?['timestamp'] != null) {
      lastMsgTimestamp = DateTime.tryParse(json['lastMessage']['timestamp'].toString());
    } else if (json['lastMessageTimestamp'] != null) { // Fallback nếu key khác
      lastMsgTimestamp = DateTime.tryParse(json['lastMessageTimestamp'].toString());
    }


    return Conversation(
      id: json['id']?.toString() ?? UniqueKey().toString(), // Cần ID duy nhất
      name: conversationName,
      avatarUrl: conversationAvatarUrl,
      lastMessageContent: json['lastMessage']?['content'] as String?,
      lastMessageTimestamp: lastMsgTimestamp,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      participantIds: pIds,
      participantsInfo: participantsInfoList,
    );
  }

  String get formattedLastTimestamp {
    if (lastMessageTimestamp == null) return '';
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final dateToFormat = DateTime(lastMessageTimestamp!.year, lastMessageTimestamp!.month, lastMessageTimestamp!.day);

      if (dateToFormat == today) {
        return DateFormat('HH:mm', 'vi_VN').format(lastMessageTimestamp!);
      } else if (dateToFormat == yesterday) {
        return 'Hôm qua';
      } else if (lastMessageTimestamp!.year == now.year) {
        return DateFormat('dd MMM', 'vi_VN').format(lastMessageTimestamp!);
      }
      return DateFormat('dd/MM/yy', 'vi_VN').format(lastMessageTimestamp!);
    } catch (e) {
      return DateFormat('dd/MM/yy').format(lastMessageTimestamp!); // Fallback đơn giản
    }
  }

// copyWith đã được thêm vào ChatProvider, nếu bạn muốn nó ở đây:
/*
  Conversation copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    String? lastMessageContent,
    DateTime? lastMessageTimestamp,
    int? unreadCount,
    List<String>? participantIds,
    List<UserProfileShort>? participantsInfo,
  }) {
    return Conversation(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      lastMessageContent: lastMessageContent ?? this.lastMessageContent,
      lastMessageTimestamp: lastMessageTimestamp ?? this.lastMessageTimestamp,
      unreadCount: unreadCount ?? this.unreadCount,
      participantIds: participantIds ?? this.participantIds,
      participantsInfo: participantsInfo ?? this.participantsInfo,
    );
  }
  */
}

// Một lớp con để chứa thông tin rút gọn của UserProfile cho participants list
// Điều này giúp tránh việc import toàn bộ UserProfile và các phụ thuộc của nó nếu không cần.
class UserProfileShort {
  final String id;
  final String username;
  final String? name;
  final String? avatarUrl;

  UserProfileShort({
    required this.id,
    required this.username,
    this.name,
    this.avatarUrl,
  });

  factory UserProfileShort.fromJson(Map<String, dynamic> json) {
    return UserProfileShort(
      id: json['id']?.toString() ?? '',
      username: json['username'] as String? ?? 'N/A',
      name: json['name'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  String get displayName {
    return name ?? username;
  }
}