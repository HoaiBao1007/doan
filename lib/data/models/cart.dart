// File: lib/data/models/cart.dart
import 'dart:convert';

class CartItem {
  final int? id; // ID của mục trong giỏ hàng (từ backend), ví dụ: 1, 2, 3
  final String productId; // ID của sản phẩm gốc, ví dụ: "32", "PROD123"
  final String? productName;
  final String? imageUrl;
  int quantity;
  final double? priceAtAddition;
  final double? currentPrice;
  final double? lineItemTotal;
  final String? addedAt;

  CartItem({
    this.id,
    required this.productId,
    this.productName,
    this.imageUrl,
    required this.quantity,
    this.priceAtAddition,
    this.currentPrice,
    this.lineItemTotal,
    this.addedAt,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    try {
      // QUAN TRỌNG: Xác định đúng tên trường chứa ID SẢN PHẨM từ API response
      // Dựa trên các hình ảnh API và lỗi "Product 32 not in cart",
      // có vẻ API trả về ID sản phẩm dưới dạng String trong trường có thể là 'productid' hoặc 'productId'.
      // Trường 'id' của CartItem là ID của chính mục đó trong giỏ hàng.

      String parsedProductId = '';
      if (json.containsKey('productId') && json['productId'] != null) {
        parsedProductId = json['productId'].toString(); // Đảm bảo là String
      } else if (json.containsKey('productid') && json['productid'] != null) { // Kiểm tra trường 'productid' (viết thường)
        parsedProductId = json['productid'].toString(); // Đảm bảo là String
      } else {
        // Nếu không có 'productId' hay 'productid', có thể API của bạn dùng một tên khác
        // hoặc đây là một lỗi trong dữ liệu trả về.
        print("CẢNH BÁO PARSE CartItem: Không tìm thấy 'productId' hoặc 'productid' trong JSON item. JSON: $json");
        // throw FormatException("Không tìm thấy ID sản phẩm (productId/productid) trong CartItem. JSON: $json");
      }
      if (parsedProductId.isEmpty && (json.containsKey('productId') || json.containsKey('productid'))) {
        print("CẢNH BÁO PARSE CartItem: parsedProductId rỗng dù key tồn tại. JSON: $json");
      }


      // Kiểm tra các trường khác tương tự nếu cần
      String? parsedImageUrl = json['imageUrl'] as String? ?? json['ImageUrl'] as String?;
      double? parsedLineItemTotal = (json['lineItemTotal'] as num?)?.toDouble() ?? (json['lineltemTotal'] as num?)?.toDouble();

      return CartItem(
        id: (json['id'] as num?)?.toInt(), // Đây là cart_item_id
        productId: parsedProductId,       // Đây là ID của sản phẩm
        productName: json['productName'] as String?,
        imageUrl: parsedImageUrl,
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
        priceAtAddition: (json['priceAtAddition'] as num?)?.toDouble(),
        currentPrice: (json['currentPrice'] as num?)?.toDouble(),
        lineItemTotal: parsedLineItemTotal,
        addedAt: json['addedAt'] as String?,
      );
    } catch (e, stackTrace) {
      print("LỖI PARSE CartItem.fromJson: $e");
      print("Stack trace: $stackTrace");
      print("JSON nhận được cho CartItem: $json");
      throw FormatException("Lỗi parse CartItem từ JSON: $e, JSON: $json");
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'imageUrl': imageUrl,
      'quantity': quantity,
      'priceAtAddition': priceAtAddition,
      'currentPrice': currentPrice,
      'lineItemTotal': lineItemTotal,
      'addedAt': addedAt,
    };
  }
}

class Cart {
  final String id; // cartId
  final String userId;
  final List<CartItem> items;
  final int? totalUniqueItems;
  final int? totalQuantity;
  final double? grandTotal;
  final String? createdAt;
  final String? updatedAt;

  Cart({
    required this.id,
    required this.userId,
    required this.items,
    this.totalUniqueItems,
    this.totalQuantity,
    this.grandTotal,
    this.createdAt,
    this.updatedAt,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    try {
      var itemsListJson = json['items'] as List?;
      List<CartItem> parsedItems = itemsListJson
          ?.map((i) => CartItem.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [];

      return Cart(
        id: json['id'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        items: parsedItems,
        totalUniqueItems: (json['totalUniqueItems'] as num?)?.toInt() ?? (json['totaluniqueltems'] as num?)?.toInt(),
        totalQuantity: (json['totalQuantity'] as num?)?.toInt(),
        grandTotal: (json['grandTotal'] as num?)?.toDouble(),
        createdAt: json['createdAt'] as String? ?? json['createdat'] as String?,
        updatedAt: json['updatedAt'] as String?,
      );
    } catch (e, stackTrace) {
      print("LỖI PARSE Cart.fromJson: $e");
      print("Stack trace: $stackTrace");
      print("JSON nhận được cho Cart: $json");
      throw FormatException("Lỗi parse Cart từ JSON: $e, JSON: $json");
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'items': items.map((item) => item.toJson()).toList(),
      'totalUniqueItems': totalUniqueItems,
      'totalQuantity': totalQuantity,
      'grandTotal': grandTotal,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class AddToCartRequest {
  final String productId;
  final int quantity;

  AddToCartRequest({required this.productId, required this.quantity});

  Map<String, dynamic> toJson() {
    return {
      'productId': productId, // API thêm vào giỏ dùng productId
      'quantity': quantity,
    };
  }
}
