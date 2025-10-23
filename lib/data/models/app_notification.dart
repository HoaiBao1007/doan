// File: lib/data/models/app_notification.dart
import 'package:flutter/material.dart'; // Cần cho IconData
import 'package:intl/intl.dart';

class AppNotification {
  final int id;
  final String userId;
  final String? orderId;
  final String message;
  final String type;
  final String status;
  final DateTime createdAt;
  bool read;

  AppNotification({
    required this.id,
    required this.userId,
    this.orderId,
    required this.message,
    required this.type,
    required this.status,
    required this.createdAt,
    required this.read,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as int? ?? 0, // Xử lý null cho id nếu API có thể trả về null
      userId: json['userId'] as String? ?? '',
      orderId: json['orderId']?.toString(),
      message: json['message'] as String? ?? 'Không có nội dung',
      type: json['type'] as String? ?? 'UNKNOWN',
      status: json['status'] as String? ?? 'UNKNOWN',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      read: json['read'] as bool? ?? false,
    );
  }

  String get formattedCreatedAt {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final dateToFormat = DateTime(createdAt.year, createdAt.month, createdAt.day);

      if (dateToFormat == today) {
        return 'Hôm nay, ${DateFormat('HH:mm', 'vi_VN').format(createdAt)}';
      } else if (dateToFormat == yesterday) {
        return 'Hôm qua, ${DateFormat('HH:mm', 'vi_VN').format(createdAt)}';
      } else if (createdAt.year == now.year) {
        return DateFormat('HH:mm - dd MMM', 'vi_VN').format(createdAt);
      }
      return DateFormat('HH:mm - dd MMM, yyyy', 'vi_VN').format(createdAt);
    } catch (e) {
      print('Lỗi format ngày tháng cho thông báo: $e');
      return DateFormat('dd/MM/yyyy HH:mm', 'vi_VN').format(createdAt); // Fallback đơn giản
    }
  }

  IconData get iconData {
    switch (type.toUpperCase()) {
      case 'ORDER':
        return Icons.receipt_long_outlined; // Icon cho đơn hàng
      case 'PROMOTION':
        return Icons.campaign_outlined; // Icon cho khuyến mãi
      case 'ADMIN':
        return Icons.admin_panel_settings_outlined; // Icon từ admin
      case 'SYSTEM':
        return Icons.settings_suggest_outlined; // Icon hệ thống
      default:
        return Icons.notifications_active_outlined; // Icon mặc định
    }
  }
}
