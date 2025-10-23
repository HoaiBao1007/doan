// File: lib/presentation/screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/app_notification.dart';
// Import UserProfile model nếu bạn cần truy cập các thuộc tính khác
// import '../../data/models/user.dart'; // Giả sử UserProfile được định nghĩa trong user.dart

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.addListener(_authListener);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initialLoadNotifications();
      }
    });
  }

  void _authListener() {
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);

    // SỬ DỤNG GETTER userProfile VÀ TRƯỜNG id (HOẶC uid) TỪ UserProfile
    final currentUserId = authProvider.userProfile?.id; // <<< THAY ĐỔI Ở ĐÂY

    if (authProvider.isAuthenticated && currentUserId != null && authProvider.authToken != null) {
      if (notificationProvider.listState == NotificationListState.initial || notificationProvider.notifications.isEmpty) {
        notificationProvider.fetchUserNotifications(currentUserId, authProvider.authToken!);
      }
    } else {
      notificationProvider.clearNotificationsOnLogout();
    }
  }

  void _initialLoadNotifications() {
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    // SỬ DỤNG GETTER userProfile VÀ TRƯỜNG id (HOẶC uid)
    final currentUserId = authProvider.userProfile?.id; // <<< THAY ĐỔI Ở ĐÂY

    if (authProvider.isAuthenticated && currentUserId != null && authProvider.authToken != null) {
      final notificationProvider = context.read<NotificationProvider>();
      if (notificationProvider.listState == NotificationListState.initial || notificationProvider.notifications.isEmpty) {
        notificationProvider.fetchUserNotifications(currentUserId, authProvider.authToken!);
      }
    }
  }

  Future<void> _refreshNotifications() async {
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    // SỬ DỤNG GETTER userProfile VÀ TRƯỜNG id (HOẶC uid)
    final currentUserId = authProvider.userProfile?.id; // <<< THAY ĐỔI Ở ĐÂY

    if (authProvider.isAuthenticated && currentUserId != null && authProvider.authToken != null) {
      await context.read<NotificationProvider>().fetchUserNotifications(
        currentUserId,
        authProvider.authToken!,
        isRefresh: true,
      );
    } else {
      print("NotificationsScreen: Không thể refresh, người dùng chưa đăng nhập.");
    }
  }

  Future<void> _handleMarkAsRead(AppNotification notification) async {
    if (!mounted || notification.read) return;
    final authProvider = context.read<AuthProvider>();
    final notificationProvider = context.read<NotificationProvider>();

    if (authProvider.isAuthenticated && authProvider.authToken != null) {
      final success = await notificationProvider.markAsRead(notification.id, authProvider.authToken!);
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể đánh dấu đã đọc. Vui lòng thử lại.')),
        );
      }
    }
  }

  @override
  void dispose() {
    Provider.of<AuthProvider>(context, listen: false).removeListener(_authListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final notificationProvider = context.watch<NotificationProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông Báo'),
        actions: [
          if (authProvider.isAuthenticated)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Tải lại',
              onPressed: _refreshNotifications,
            ),
        ],
      ),
      body: Builder(
        builder: (BuildContext scaffoldContext) {
          if (!authProvider.isAuthenticated) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Vui lòng đăng nhập để xem thông báo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            );
          }

          // SỬ DỤNG GETTER userProfile VÀ TRƯỜNG id (HOẶC uid)
          final currentUserId = authProvider.userProfile?.id; // <<< THAY ĐỔI Ở ĐÂY
          if (currentUserId == null && authProvider.isAuthenticated) {
            // Trường hợp đã authenticated nhưng userProfile là null (có thể đang trong quá trình lấy)
            // Hoặc nếu tryAutoLogin chưa kịp set userProfile
            if (authProvider.authStatus == AuthStatus.checking || authProvider.authStatus == AuthStatus.authenticating){
              return const Center(child: CircularProgressIndicator());
            }
            return const Center(child: Text("Đang lấy thông tin người dùng..."));
          }

          switch (notificationProvider.listState) {
            case NotificationListState.loading:
              if (notificationProvider.notifications.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              break;
            case NotificationListState.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'Lỗi khi tải thông báo',
                        style: theme.textTheme.titleLarge?.copyWith(color: Colors.red[700]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        notificationProvider.errorMessage ?? "Đã xảy ra lỗi không xác định.",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Thử lại'),
                        onPressed: _refreshNotifications,
                      )
                    ],
                  ),
                ),
              );
            case NotificationListState.loaded:
            case NotificationListState.initial:
              if (notificationProvider.notifications.isEmpty && notificationProvider.listState == NotificationListState.loaded) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none_outlined, size: 60, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text('Bạn không có thông báo nào.', style: TextStyle(fontSize: 17, color: Colors.grey)),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tải lại'),
                        onPressed: _refreshNotifications,
                      )
                    ],
                  ),
                );
              }
              break;
          }

          if (notificationProvider.listState == NotificationListState.initial && notificationProvider.notifications.isEmpty && authProvider.isAuthenticated) {
            // Nếu là initial, rỗng và đã đăng nhập, có thể _authListener chưa kịp chạy hoặc fetch lần đầu
            // Hiển thị loading nhẹ hoặc chờ _authListener trigger fetch
            return const Center(child: Text("Đang kiểm tra thông báo...", style: TextStyle(color: Colors.grey)));
          }

          return RefreshIndicator(
            onRefresh: _refreshNotifications,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              itemCount: notificationProvider.notifications.length,
              itemBuilder: (ctx, index) {
                final notification = notificationProvider.notifications[index];
                final bool isUnread = !notification.read;
                return Material(
                  color: isUnread ? theme.primaryColor.withOpacity(0.08) : theme.canvasColor,
                  child: InkWell(
                    onTap: () {
                      print('Nhấn vào thông báo ID: ${notification.id}, Nội dung: ${notification.message}');
                      if (isUnread) {
                        _handleMarkAsRead(notification);
                      }
                      // TODO: Xử lý điều hướng dựa trên notification.type và notification.orderId
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: theme.colorScheme.primaryContainer.withOpacity(0.6),
                                child: Icon(
                                  notification.iconData,
                                  color: theme.colorScheme.onPrimaryContainer,
                                  size: 24,
                                ),
                              ),
                              if (isUnread)
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                        color: theme.colorScheme.error,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: theme.canvasColor, width: 1.5)
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notification.message,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: isUnread ? FontWeight.w600 : FontWeight.normal,
                                    color: isUnread ? theme.textTheme.bodyLarge?.color : theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  notification.formattedCreatedAt,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (ctx, index) => Divider(
                height: 0.5,
                thickness: 0.5,
                indent: 70,
                endIndent: 16,
                color: theme.dividerColor.withOpacity(0.5),
              ),
            ),
          );
        },
      ),
    );
  }
}
