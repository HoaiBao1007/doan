// File: lib/data/models/order_item.dart

class OrderItem {
  // API response cho items trong order có productId là số,
  // nhưng để nhất quán với cách bạn có thể dùng productId ở nơi khác (ví dụ: String từ Product model),
  // chúng ta có thể parse nó thành String. Hoặc giữ nguyên là int nếu bạn muốn.
  final String productId;
  final String? productName;
  final int quantity;
  final double price; // Giá tại thời điểm đặt hàng
  final double? subtotal; // Thường là quantity * price

  OrderItem({
    required this.productId,
    this.productName,
    required this.quantity,
    required this.price,
    this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      // API response có thể trả về productId là số hoặc chuỗi. Chuyển thành String cho nhất quán.
      productId: (json['productId'] ?? json['productid'])?.toString() ?? '',
      productName: json['productName'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    // Hàm này có thể không cần thiết nếu OrderItem chỉ dùng để hiển thị response từ API
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
      'subtotal': subtotal,
    };
  }
}
