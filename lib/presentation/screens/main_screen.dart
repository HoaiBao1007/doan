// File: lib/presentation/screens/main_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/notification_provider.dart'; // <<< THÊM IMPORT NÀY
import 'product_list_screen.dart';
import 'profile_screen.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'search_screen.dart';
import 'notifications_screen.dart'; // <<< THÊM IMPORT NÀY

// Xóa NotificationsScreenPlaceholder nếu không dùng ở đâu khác
// class NotificationsScreenPlaceholder extends StatelessWidget { ... }

class MessagesScreenPlaceholder extends StatelessWidget {
  const MessagesScreenPlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tin Nhắn')),
      body: const Center(child: Text('Màn hình Tin Nhắn (Chưa triển khai)', style: TextStyle(fontSize: 18))),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const ProductListScreen(),
    const CategoriesScreen(),
    const NotificationsScreen(), // <<< SỬ DỤNG NOTIFICATIONSSCREEN THỰC SỰ
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    // Nếu nhấn vào tab thông báo, và đã ở tab thông báo, có thể refresh
    // if (index == 2 && _selectedIndex == 2) {
    //   final authProvider = Provider.of<AuthProvider>(context, listen: false);
    //   if (authProvider.isAuthenticated && authProvider.currentUser != null && authProvider.authToken != null) {
    //      Provider.of<NotificationProvider>(context, listen: false).fetchUserNotifications(
    //        authProvider.currentUser!.uid,
    //        authProvider.authToken!,
    //        isRefresh: true
    //      );
    //   }
    // }
    setState(() {
      _selectedIndex = index;
    });
  }

  void _navigateToCartScreen(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isAuthenticated) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen()));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng đăng nhập để xem giỏ hàng.')),
        );
      }
    }
  }

  void _navigateToSearchScreen(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchScreen()));
  }

  void _navigateToMessagesScreen(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isAuthenticated) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MessagesScreenPlaceholder()));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng đăng nhập để xem tin nhắn.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: GestureDetector(
          onTap: () => _navigateToSearchScreen(context),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant.withOpacity(0.7), // Màu nền cho thanh tìm kiếm
                borderRadius: BorderRadius.circular(20.0), // Bo tròn hơn
                border: Border.all(color: theme.dividerColor.withOpacity(0.3))
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: theme.hintColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tìm kiếm sản phẩm...',
                    style: TextStyle(color: theme.hintColor, fontSize: 14.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            tooltip: 'Tin nhắn',
            onPressed: () => _navigateToMessagesScreen(context),
          ),
          Consumer<CartProvider>(
            builder: (ctx, cartPv, child) {
              if (!authProvider.isAuthenticated) {
                return IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  tooltip: 'Giỏ hàng',
                  onPressed: () => _navigateToCartScreen(context),
                );
              }
              final cart = cartPv.currentCart;
              final itemCount = cart?.totalQuantity ?? cart?.items.length ?? 0;
              return Badge(
                label: Text(itemCount.toString()),
                isLabelVisible: cartPv.isCartInitialized && itemCount > 0,
                backgroundColor: theme.colorScheme.error,
                textColor: theme.colorScheme.onError,
                offset: const Offset(-2, 2), // Điều chỉnh vị trí badge
                child: child,
              );
            },
            child: IconButton(
              icon: const Icon(Icons.shopping_cart_outlined),
              tooltip: 'Giỏ hàng',
              onPressed: () => _navigateToCartScreen(context),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            activeIcon: Icon(Icons.category),
            label: 'Danh Mục',
          ),
          BottomNavigationBarItem(
            icon: Consumer<NotificationProvider>( // Sử dụng Consumer để lấy số thông báo chưa đọc
              builder: (context, notificationProv, child) {
                final unreadCount = notificationProv.unreadCount;
                return Badge(
                  label: Text(unreadCount.toString()),
                  isLabelVisible: unreadCount > 0,
                  backgroundColor: theme.colorScheme.error,
                  textColor: theme.colorScheme.onError,
                  offset: const Offset(10, -8), // Điều chỉnh vị trí badge cho icon
                  child: child,
                );
              },
              child: const Icon(Icons.notifications_none_outlined),
            ),
            activeIcon: const Icon(Icons.notifications),
            label: 'Thông báo',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Tài khoản',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: theme.primaryColor,
        unselectedItemColor: Colors.grey[700],
        showUnselectedLabels: true,
        selectedFontSize: 12.5,
        unselectedFontSize: 12,
        backgroundColor: theme.cardColor, // Màu nền cho BottomNavigationBar
        elevation: 8.0, // Thêm đổ bóng
      ),
    );
  }
}
