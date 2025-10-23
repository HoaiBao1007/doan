import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/order.dart';
import '../../data/models/order_item.dart';
import '../../data/models/address.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  final Order? order;

  const OrderDetailScreen({super.key, required this.orderId, this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<void> _fetchOrderDetailFuture;

  @override
  void initState() {
    super.initState();
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    if (widget.order == null || widget.order!.id != widget.orderId) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isAuthenticated && authProvider.authToken != null) {
        _fetchOrderDetailFuture = orderProvider.fetchOrderDetail(authProvider.authToken!, widget.orderId);
      } else {
        _fetchOrderDetailFuture = Future.value();
      }
    } else {
      if (widget.order != null) {
        _fetchOrderDetailFuture = Future.value();
      } else {
        _fetchOrderDetailFuture = Future.value();
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Widget _buildAddressCard(String title, Address address, BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(address.addressLine1),
            if (address.addressLine2 != null && address.addressLine2!.isNotEmpty)
              Text(address.addressLine2!),
            Text('${address.city}, ${address.postalCode}'),
            Text(address.country),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(OrderItem item, BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final double itemSubtotal = item.subtotal != null && item.subtotal! >= 0
        ? item.subtotal!
        : (item.price * item.quantity);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: SizedBox(
          width: 60,
          height: 60,
          child: (item.productName != null && item.productName!.toLowerCase().contains("cuckoo"))
              ? const Icon(Icons.rice_bowl, size: 40, color: Colors.brown)
              : (item.productName != null && item.productName!.toLowerCase().contains("laptop"))
              ? const Icon(Icons.laptop_chromebook, size: 40, color: Colors.blueGrey)
              : const Icon(Icons.inventory_2_outlined, size: 40, color: Colors.grey),
        ),
        title: Text(item.productName ?? 'Sản phẩm không tên', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Số lượng: ${item.quantity}\nĐơn giá: ${currencyFormatter.format(item.price)}'),
        trailing: Text(currencyFormatter.format(itemSubtotal), style: const TextStyle(fontWeight: FontWeight.w500)),
        isThreeLine: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    Order? displayOrder = widget.order;

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi Tiết Đơn Hàng #${widget.orderId}'),
      ),
      body: FutureBuilder(
        future: (widget.order == null || widget.order!.id != widget.orderId) ? _fetchOrderDetailFuture : Future.value(),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && widget.order == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Consumer<OrderProvider>(
            builder: (ctx, orderData, child) {
              if (widget.order == null) {
                displayOrder = orderData.selectedOrder;
              }

              if (orderData.orderDetailStatus == OrderDetailStatus.loading && displayOrder == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (orderData.orderDetailStatus == OrderDetailStatus.error && displayOrder == null) {
                return Center(
                  child: Text(orderData.orderDetailErrorMessage ?? 'Lỗi khi tải chi tiết đơn hàng.'),
                );
              }
              if (displayOrder == null) {
                return const Center(child: Text('Không tìm thấy thông tin đơn hàng.'));
              }

              final order = displayOrder!;
              final double itemsTotal = order.items.fold(0.0, (sum, item) {
                return sum + (item.subtotal ?? (item.price * item.quantity));
              });

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mã đơn hàng: #${order.id}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Ngày đặt: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.parse(order.orderDate))}'),
                    Text('Trạng thái: ${order.status}', style: TextStyle(fontWeight: FontWeight.bold, color: _getStatusColor(order.status))),
                    Text('Phương thức thanh toán: ${order.paymentMethod}'),
                    if (order.paymentTransactionId != null) Text('Mã giao dịch TT: ${order.paymentTransactionId}'),
                    const SizedBox(height: 16),
                    const Divider(),
                    Text('Sản phẩm đã đặt:', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: order.items.length,
                      itemBuilder: (ctx, i) => _buildOrderItem(order.items[i], context),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    _buildAddressCard('Địa Chỉ Giao Hàng', order.shippingAddress, context),
                    _buildAddressCard('Địa Chỉ Thanh Toán', order.billingAddress, context),
                    const SizedBox(height: 16),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tổng tiền hàng:', style: Theme.of(context).textTheme.titleMedium),
                        Text(currencyFormatter.format(itemsTotal), style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('THÀNH TIỀN:', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        Text(
                          currencyFormatter.format(order.totalAmount),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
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