// File: lib/data/models/product.dart

class Product {
  final int id;
  final String? sku;
  final String name;
  final String? description;
  final double price;
  final int stockQuantity;
  final String? imageUrl;
  final bool isActive;
  final int? categoryId;
  final String? categoryName;
  final String? createdAt;
  final String? updatedAt;
  final String? sellerId; // Thêm trường sellerId

  Product({
    required this.id,
    this.sku,
    required this.name,
    this.description,
    required this.price,
    required this.stockQuantity,
    this.imageUrl,
    required this.isActive,
    this.categoryId,
    this.categoryName,
    this.createdAt,
    this.updatedAt,
    this.sellerId,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    try {
      return Product(
        id: (json['id'] as num?)?.toInt() ?? 0,
        sku: json['sku'] as String?,
        name: json['name'] as String? ?? 'Sản phẩm không tên',
        description: json['description'] as String?,
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        stockQuantity: (json['stockQuantity'] as num?)?.toInt() ?? 0,
        imageUrl: json['imageUrl'] as String?,
        isActive: json['active'] as bool? ?? json['isActive'] as bool? ?? false,
        categoryId: (json['categoryId'] as num?)?.toInt(),
        categoryName: json['categoryName'] as String?,
        createdAt: json['createdAt'] as String?,
        updatedAt: json['updatedAt'] as String?,
        sellerId: json['userId'] as String?, // Ánh xạ từ 'userId' trong JSON
      );
    } catch (e, stackTrace) {
      print("LỖI PARSE Product.fromJson: $e");
      print("Stack trace: $stackTrace");
      print("JSON nhận được cho Product: $json");
      throw FormatException("Lỗi parse Product từ JSON: $e, JSON: $json");
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sku': sku,
      'name': name,
      'description': description,
      'price': price,
      'stockQuantity': stockQuantity,
      'imageUrl': imageUrl,
      'active': isActive,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'sellerId': sellerId,
    };
  }
}

class ProductListApiResponse {
  final List<Product> products;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isLastPage;
  final bool isFirstPage;

  ProductListApiResponse({
    required this.products,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.isLastPage,
    required this.isFirstPage,
  });

  factory ProductListApiResponse.fromJson(Map<String, dynamic> json) {
    try {
      var productListJson = json['content'] as List?;
      List<Product> products = productListJson
          ?.map((i) => Product.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [];

      final pageable = json['pageable'];
      int pageNum = 0;
      int pageSizeNum = 0;
      bool firstPage = true;

      if (pageable is Map<String, dynamic>) {
        pageNum = (pageable['pageNumber'] as num?)?.toInt() ?? 0;
        pageSizeNum = (pageable['pageSize'] as num?)?.toInt() ?? 0;
      } else {
        pageNum = (json['number'] as num?)?.toInt() ?? 0;
        pageSizeNum = (json['size'] as num?)?.toInt() ?? 0;
      }

      firstPage = json['first'] as bool? ?? (pageNum == 0);

      return ProductListApiResponse(
        products: products,
        pageNumber: pageNum,
        pageSize: pageSizeNum,
        totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
        totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
        isLastPage: json['last'] as bool? ?? (pageNum >= ((json['totalPages'] as num?)?.toInt() ?? 1) - 1),
        isFirstPage: firstPage,
      );
    } catch (e, stackTrace) {
      print("LỖI PARSE ProductListApiResponse.fromJson: $e");
      print("Stack trace: $stackTrace");
      print("JSON nhận được cho ProductListApiResponse: $json");
      throw FormatException("Lỗi parse ProductListApiResponse từ JSON: $e, JSON: $json");
    }
  }

  factory ProductListApiResponse.empty() {
    return ProductListApiResponse(
      products: [],
      pageNumber: 0,
      pageSize: 0,
      totalElements: 0,
      totalPages: 0,
      isLastPage: true,
      isFirstPage: true,
    );
  }
}