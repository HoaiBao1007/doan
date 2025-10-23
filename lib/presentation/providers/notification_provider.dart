// File: lib/presentation/providers/notification_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/app_notification.dart'; // Đường dẫn đến model
import '../../data/repositories/notification_repository.dart'; // Đường dẫn đến repository

enum NotificationListState { initial, loading, loaded, error }

class NotificationProvider with ChangeNotifier {
  final NotificationRepository _notificationRepository;

  NotificationProvider({NotificationRepository? notificationRepository})
      : _notificationRepository = notificationRepository ?? NotificationRepository();

  NotificationListState _listState = NotificationListState.initial;
  List<AppNotification> _notifications = [];
  String? _errorMessage;
  int _unreadCount = 0;

  NotificationListState get listState => _listState;
  List<AppNotification> get notifications => _notifications;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _unreadCount;

  Future<void> fetchUserNotifications(String userId, String token, {bool isRefresh = false}) async {
    if (_listState == NotificationListState.loading && !isRefresh) return;

    _listState = NotificationListState.loading;
    _errorMessage = null;
    if (isRefresh) {
      // Có thể không clear _notifications ngay để UI không bị trống hoàn toàn khi refresh
    }
    // Chỉ notify nếu list rỗng hoặc là refresh để tránh nháy UI không cần thiết
    if (_notifications.isEmpty || isRefresh) {
      notifyListeners();
    }


    try {
      final fetchedNotifications = await _notificationRepository.getUserNotifications(userId, token);
      // Sắp xếp thông báo, mới nhất lên đầu
      fetchedNotifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _notifications = fetchedNotifications;
      _updateUnreadCount();
      _listState = NotificationListState.loaded;
    } catch (e) {
      print('NotificationProvider: Lỗi khi fetch thông báo cho user $userId - $e');
      _errorMessage = e.toString();
      _listState = NotificationListState.error;
      // Cân nhắc có nên clear _notifications khi lỗi không, ví dụ:
      // _notifications = [];
      // _unreadCount = 0;
    }
    notifyListeners();
  }

  Future<bool> markAsRead(int notificationId, String token) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);

    // Nếu thông báo không tồn tại hoặc đã đọc rồi thì không làm gì
    if (index == -1 || _notifications[index].read) {
      return _notifications[index].read; // Trả về trạng thái đọc hiện tại
    }

    // Tạo một bản sao của thông báo để cập nhật UI ngay lập tức (optimistic update)
    // AppNotification originalNotification = _notifications[index];
    // _notifications[index].read = true;
    // _updateUnreadCount();
    // notifyListeners(); // Cập nhật UI trước

    try {
      final success = await _notificationRepository.markNotificationAsRead(notificationId, token);
      if (success) {
        // API thành công, trạng thái UI đã đúng (nếu có optimistic update)
        // Nếu không có optimistic update, cập nhật ở đây:
        if (_notifications.any((n) => n.id == notificationId)) {
          _notifications.firstWhere((n) => n.id == notificationId).read = true;
          _updateUnreadCount();
          notifyListeners();
        }
        return true;
      } else {
        // API thất bại, khôi phục lại trạng thái (nếu có optimistic update)
        // _notifications[index] = originalNotification;
        // _updateUnreadCount();
        // notifyListeners();
        return false;
      }
    } catch (e) {
      print('NotificationProvider: Lỗi khi đánh dấu đã đọc ID $notificationId - $e');
      // Khôi phục lại trạng thái (nếu có optimistic update)
      // _notifications[index] = originalNotification;
      // _updateUnreadCount();
      // notifyListeners();
      return false;
    }
  }

  void _updateUnreadCount() {
    _unreadCount = _notifications.where((n) => !n.read).length;
  }

  void clearNotificationsOnLogout() {
    _notifications = [];
    _listState = NotificationListState.initial;
    _errorMessage = null;
    _unreadCount = 0;
    notifyListeners();
  }
}
