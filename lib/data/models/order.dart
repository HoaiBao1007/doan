// File: lib/data/models/order.dart
import 'address.dart'; // Đảm bảo import Address model
import 'order_item.dart'; // Đảm bảo import OrderItem model

class Order {
  final int id;
  final String userId;
  final List<OrderItem> items;
  final String orderDate;
  final String status;
  final double totalAmount;
  final Address shippingAddress;
  final Address billingAddress;
  final String paymentMethod;
  final String? paymentTransactionId;
  final String createdAt;
  final String? updatedAt;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.orderDate,
    required this.status,
    required this.totalAmount,
    required this.shippingAddress,
    required this.billingAddress,
    required this.paymentMethod,
    this.paymentTransactionId,
    required this.createdAt,
    this.updatedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    var itemsListJson = json['items'] as List?;
    List<OrderItem> parsedItems = itemsListJson
        ?.map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
        .toList() ??
        [];

    // API response cho address có thể là null nếu không được cung cấp đầy đủ,
    // nên cần kiểm tra null trước khi gọi Address.fromJson
    Map<String, dynamic> shippingAddrJson = json['shippingAddress'] is Map<String, dynamic>
        ? json['shippingAddress']
        : {};
    Map<String, dynamic> billingAddrJson = json['billingAddress'] is Map<String, dynamic>
        ? json['billingAddress']
        : {};


    return Order(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: json['userId'] as String? ?? '',
      items: parsedItems,
      orderDate: json['orderDate'] as String? ?? '',
      status: json['status'] as String? ?? 'UNKNOWN',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      shippingAddress: Address.fromJson(shippingAddrJson),
      billingAddress: Address.fromJson(billingAddrJson),
      paymentMethod: json['paymentMethod'] as String? ?? '',
      paymentTransactionId: json['paymentTransactionId'] as String?,
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'items': items.map((item) => item.toJson()).toList(),
      'orderDate': orderDate,
      'status': status,
      'totalAmount': totalAmount,
      'shippingAddress': shippingAddress.toJson(),
      'billingAddress': billingAddress.toJson(),
      'paymentMethod': paymentMethod,
      'paymentTransactionId': paymentTransactionId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
