// File: lib/data/models/category.dart
class Category {
  final int id;
  final String name;
  final String? description;
  final String createdAt; // Giữ kiểu String nếu API trả về String
  final String updatedAt; // Giữ kiểu String nếu API trả về String
  final List<dynamic>? products; // API của bạn trả về null cho trường này
  final bool active;
  final String? imageUrl; // Thêm trường này nếu API có thể trả về URL hình ảnh cho danh mục

  Category({
    required this.id,
    required this.name,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    this.products,
    required this.active,
    this.imageUrl, // Khởi tạo
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      createdAt: json['createdAt'] as String, // Parse thẳng là String
      updatedAt: json['updatedAt'] as String, // Parse thẳng là String
      products: json['products'] as List<dynamic>?,
      active: json['active'] as bool,
      imageUrl: json['imageUrl'] as String?, // Parse imageUrl nếu có
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'products': products,
      'active': active,
      'imageUrl': imageUrl,
    };
  }
}