// File: lib/presentation/screens/order_history_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/order.dart';
import 'order_detail_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late Future<void> _fetchOrdersFuture;

  @override
  void initState() {
    super.initState();
    _fetchOrdersFuture = _initializeOrders();
  }

  Future<void> _initializeOrders() async {
    if (!mounted) return Future.value();

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isAuthenticated && authProvider.authToken != null) {
      if (authProvider.userProfile != null) {
        // SỬ DỤNG userProfile.username THAY VÌ userProfile.id
        final username = authProvider.userProfile!.username; // LẤY USERNAME
        final token = authProvider.authToken!;

        print("OrderHistoryScreen (_initializeOrders) - Auth Token: $token");
        print("OrderHistoryScreen (_initializeOrders) - Username: $username"); // ĐỔI TÊN BIẾN IN RA

        return Provider.of<OrderProvider>(context, listen: false)
            .fetchUserOrders(token, username); // TRUYỀN USERNAME
      } else {
        print(
            "OrderHistoryScreen (_initializeOrders): User profile is not available yet. Orders will not be fetched initially.");
        return Future.value();
      }
    } else {
      print(
          "OrderHistoryScreen (_initializeOrders): User not authenticated or no token. Orders will not be fetched.");
      return Future.value();
    }
  }

  Future<void> _refreshOrders(BuildContext context) async {
    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isAuthenticated && authProvider.authToken != null) {
      if (authProvider.userProfile != null) {
        // SỬ DỤNG userProfile.username
        final username = authProvider.userProfile!.username; // LẤY USERNAME
        final token = authProvider.authToken!;

        print("OrderHistoryScreen (_refreshOrders) - Auth Token: $token");
        print("OrderHistoryScreen (_refreshOrders) - Username: $username"); // ĐỔI TÊN BIẾN IN RA

        await Provider.of<OrderProvider>(context, listen: false)
            .fetchUserOrders(token, username); // TRUYỀN USERNAME
      } else {
        print(
            "OrderHistoryScreen (_refreshOrders): User profile is not available on refresh.");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Không thể tải thông tin người dùng để làm mới đơn hàng.')),
          );
        }
      }
    } else {
      print(
          "OrderHistoryScreen (_refreshOrders): User not authenticated or no token.");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Bạn chưa đăng nhập hoặc phiên đã hết hạn để làm mới đơn hàng.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter =
    NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch Sử Đơn Hàng'),
      ),
      body: FutureBuilder(
        future: _fetchOrdersFuture,
        builder: (ctx, snapshot) {
          final orderProvider =
          Provider.of<OrderProvider>(context, listen: false);

          if (snapshot.connectionState == ConnectionState.waiting &&
              orderProvider.orderListStatus != OrderListStatus.loaded) {
            return const Center(child: CircularProgressIndicator());
          }

          return Consumer<OrderProvider>(
            builder: (ctx, orderData, child) {
              if (orderData.orderListStatus == OrderListStatus.loading &&
                  orderData.userOrders.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (orderData.orderListStatus == OrderListStatus.error) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          orderData.orderListErrorMessage ??
                              'Lỗi khi tải lịch sử đơn hàng.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _fetchOrdersFuture = _initializeOrders();
                          });
                        },
                        child: const Text('Thử lại'),
                      )
                    ],
                  ),
                );
              }
              if (orderData.userOrders.isEmpty) {
                final authProvider =
                Provider.of<AuthProvider>(context, listen: false);
                if (authProvider.isAuthenticated &&
                    authProvider.userProfile == null &&
                    orderData.orderListStatus != OrderListStatus.loading) {
                  return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Đang tải thông tin người dùng...',
                              style: TextStyle(fontSize: 16)),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _fetchOrdersFuture = _initializeOrders();
                              });
                            },
                            child: const Text('Thử tải lại'),
                          )
                        ],
                      )
                  );
                }
                return const Center(
                  child: Text('Bạn chưa có đơn hàng nào.',
                      style: TextStyle(fontSize: 16)),
                );
              }
              return RefreshIndicator(
                onRefresh: () => _refreshOrders(context),
                child: ListView.builder(
                  itemCount: orderData.userOrders.length,
                  itemBuilder: (ctx, i) {
                    final order = orderData.userOrders[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      child: ListTile(
                        title: Text('Đơn hàng #${order.id}',
                            style:
                            const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                'Ngày đặt: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(order.orderDate))}'),
                            Text(
                                'Tổng tiền: ${currencyFormatter.format(order.totalAmount)}'),
                            Text(
                                'Trạng thái: ${order.status}',
                                style: TextStyle(
                                    color: _getStatusColor(order.status))),
                          ],
                        ),
                        trailing:
                        const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => OrderDetailScreen(
                                  orderId: order.id, order: order),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
      case 'PROCESSING':
        return Colors.orange.shade700;
      case 'SHIPPED':
        return Colors.blue.shade700;
      case 'DELIVERED':
      case 'COMPLETED':
        return Colors.green.shade700;
      case 'CANCELLED':
      case 'RETURNED':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }
}