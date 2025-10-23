// File: lib/presentation/screens/order_success_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Cho định dạng tiền tệ
import '../../data/models/order.dart'; // Import Order model
import 'product_list_screen.dart'; // Để điều hướng về trang chủ
import 'order_detail_screen.dart'; // Để xem chi tiết đơn hàng vừa tạo

class OrderSuccessScreen extends StatelessWidget {
  final Order createdOrder;

  const OrderSuccessScreen({super.key, required this.createdOrder});

  // static const routeName = '/order-success'; // Nếu bạn dùng named routes

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đặt Hàng Thành Công!'),
        automaticallyImplyLeading: false, // Không hiển thị nút back mặc định
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: 'Về Trang Chủ',
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          )
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.check_circle_outline, color: Colors.green.shade700, size: 100),
              const SizedBox(height: 24),
              Text(
                'Cảm ơn bạn đã đặt hàng!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Đơn hàng #${createdOrder.id} của bạn đã được tạo thành công.',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Tổng tiền: ${currencyFormatter.format(createdOrder.totalAmount)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('Xem Chi Tiết Đơn Hàng'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    // Thay thế màn hình hiện tại bằng OrderDetailScreen
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        // Truyền cả orderId và order object để OrderDetailScreen có thể hiển thị ngay
                        // hoặc fetch lại nếu cần thông tin mới nhất.
                        builder: (_) => OrderDetailScreen(orderId: createdOrder.id, order: createdOrder),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('Tiếp Tục Mua Sắm'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    // Quay về màn hình đầu tiên trong stack (thường là ProductListScreen)
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
