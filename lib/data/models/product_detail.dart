class ProductDetail {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stockQuantity;
  final String categoryId;
  final String imageUrl;
  final String sellerId;
  final String username;
  final bool active;

  ProductDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stockQuantity,
    required this.categoryId,
    required this.imageUrl,
    required this.sellerId,
    required this.username,
    required this.active,
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    return ProductDetail(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      stockQuantity: json['stockQuantity'],
      categoryId: json['categoryId'],
      imageUrl: json['imageUrl'],
      sellerId: json['sellerId'],
      username: json['username'],
      active: json['active'],
    );
  }
}