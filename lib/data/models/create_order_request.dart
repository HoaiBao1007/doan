// File: lib/data/models/create_order_request.dart
import 'address.dart'; // Đảm bảo import Address model

class CreateOrderRequest {
  final Address shippingAddress;
  final Address billingAddress;
  final String paymentMethod;
  // API không yêu cầu cartId trong body request này,
  // nó sẽ tự động lấy từ giỏ hàng hiện tại của người dùng đã xác thực trên server.

  CreateOrderRequest({
    required this.shippingAddress,
    required this.billingAddress,
    required this.paymentMethod,
  });

  Map<String, dynamic> toJson() {
    return {
      'shippingAddress': shippingAddress.toJson(),
      'billingAddress': billingAddress.toJson(),
      'paymentMethod': paymentMethod,
    };
  }
}
