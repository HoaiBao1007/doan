// File: lib/presentation/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/user.dart'; // Import UserProfile
import 'order_history_screen.dart'; // THÊM IMPORT CHO MÀN HÌNH LỊCH SỬ ĐƠN HÀNG

class ProfileScreen extends StatelessWidget {
  // (Tùy chọn) Route name cho navigation
  // static const routeName = '/profile';

  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Lắng nghe thay đổi từ AuthProvider để lấy thông tin người dùng
    final authProvider = context.watch<AuthProvider>();
    final UserProfile? user = authProvider.userProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tài Khoản'), // Có thể đổi thành 'Tài Khoản Của Tôi'
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: () async {
              // Hiển thị dialog xác nhận trước khi đăng xuất
              final confirmLogout = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Xác nhận Đăng xuất'),
                  content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
                  actions: <Widget>[
                    TextButton(
                      child: const Text('Hủy'),
                      onPressed: () {
                        Navigator.of(ctx).pop(false); // Trả về false
                      },
                    ),
                    TextButton(
                      child: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        Navigator.of(ctx).pop(true); // Trả về true
                      },
                    ),
                  ],
                ),
              );

              if (confirmLogout == true) {
                // ignore: use_build_context_synchronously
                await authProvider.logout();
                // Sau khi logout, Consumer trong main.dart sẽ tự động điều hướng về LoginScreen
                // Hoặc nếu bạn muốn đảm bảo nó quay về trang đầu tiên của stack:
                // if (Navigator.of(context).canPop()) {
                //    Navigator.of(context).popUntil((route) => route.isFirst);
                // }
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Gọi fetchUserProfile để làm mới thông tin khi người dùng kéo xuống
          if (authProvider.isAuthenticated && authProvider.authToken != null) { // Kiểm tra cả authToken
            await authProvider.fetchUserProfile();
          }
        },
        child: (authProvider.authStatus == AuthStatus.checking || authProvider.authStatus == AuthStatus.authenticating) && user == null
            ? const Center(child: CircularProgressIndicator())
            : user == null
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_off_outlined, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Không thể tải thông tin người dùng.', style: TextStyle(fontSize: 16)),
              const Text('Vui lòng thử lại hoặc đăng nhập.', style: TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
                onPressed: () {
                  if (authProvider.isAuthenticated && authProvider.authToken != null) {
                    authProvider.fetchUserProfile();
                  } else {
                    // TODO: Điều hướng về trang login nếu không authenticated và không có token
                    // Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Bạn chưa đăng nhập hoặc phiên đã hết hạn.')),
                    );
                  }
                },
              )
            ],
          ),
        )
            : ListView(
          padding: const EdgeInsets.all(16.0),
          children: <Widget>[
            _buildProfileHeader(context, user),
            const SizedBox(height: 24),
            const Text("Thông tin chung", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
            Card( // Bọc các ListTile thông tin trong Card cho đẹp hơn
              elevation: 1,
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                children: [
                  _buildInfoTile(context, Icons.person_outline, 'Tên đăng nhập', user.username),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildInfoTile(context, Icons.badge_outlined, 'Họ và Tên', user.name ?? 'Chưa cập nhật'),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildInfoTile(context, Icons.email_outlined, 'Email', user.email),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildInfoTile(context, Icons.cake_outlined, 'Ngày sinh', user.dob ?? 'Chưa cập nhật'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text("Hoạt động", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
            Card(
              elevation: 1,
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                children: [
                  // THÊM MỤC XEM LỊCH SỬ ĐƠN HÀNG Ở ĐÂY
                  ListTile(
                    leading: Icon(Icons.history_edu_outlined, color: Theme.of(context).colorScheme.primary),
                    title: const Text('Lịch Sử Mua Hàng', style: TextStyle(fontWeight: FontWeight.w500)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  // Thêm các mục khác nếu cần, ví dụ:
                  // _buildInfoTile(context, Icons.favorite_border_outlined, 'Sản phẩm yêu thích', 'Xem danh sách'),
                  // const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.settings_outlined, color: Theme.of(context).colorScheme.primary),
                    title: const Text('Cài đặt tài khoản', style: TextStyle(fontWeight: FontWeight.w500)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Chức năng cài đặt tài khoản chưa được triển khai.')),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            // Nút chỉnh sửa có thể đặt ở đây hoặc trong AppBar
            // Center(
            //   child: ElevatedButton.icon(
            //     icon: const Icon(Icons.edit_outlined),
            //     label: const Text('Chỉnh sửa thông tin'),
            //     onPressed: () {
            //       // TODO: Điều hướng đến màn hình chỉnh sửa profile
            //       ScaffoldMessenger.of(context).showSnackBar(
            //         const SnackBar(content: Text('Chức năng chỉnh sửa chưa được triển khai.')),
            //       );
            //     },
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserProfile user) {
    return Center( // Đưa header vào giữa
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            // Hiển thị ảnh đại diện nếu có
            backgroundImage: (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                ? NetworkImage(user.avatarUrl!)
                : null,
            child: (user.avatarUrl == null || user.avatarUrl!.isEmpty)
                ? Text(
              user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : 'A',
              style: TextStyle(fontSize: 40, color: Theme.of(context).colorScheme.onPrimaryContainer),
            )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            user.displayName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (user.email.isNotEmpty) // Chỉ hiển thị email nếu có
            Text(
              user.email,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(BuildContext context, IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
      subtitle: Text(value.isNotEmpty ? value : 'Chưa cập nhật', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 16)),
    );
  }
}