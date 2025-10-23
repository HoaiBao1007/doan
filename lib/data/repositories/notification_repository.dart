// File: lib/data/repositories/notification_repository.dart
import '../models/app_notification.dart'; // Đường dẫn đến model
import '../datasources/remote/notification_api_service.dart'; // Đường dẫn đến service

class NotificationRepository {
  final NotificationApiService _apiService;

  NotificationRepository({NotificationApiService? apiService})
      : _apiService = apiService ?? NotificationApiService();

  Future<List<AppNotification>> getUserNotifications(String userId, String token) async {
    try {
      return await _apiService.getUserNotifications(userId, token);
    } catch (e) {
      print('Lỗi trong NotificationRepository.getUserNotifications cho user $userId: $e');
      rethrow; // Ném lại lỗi để lớp trên (Provider) xử lý
    }
  }

  Future<bool> markNotificationAsRead(int notificationId, String token) async {
    try {
      return await _apiService.markNotificationAsRead(notificationId, token);
    } catch (e) {
      print('Lỗi trong NotificationRepository.markNotificationAsRead (ID: $notificationId): $e');
      rethrow;
    }
  }
}
