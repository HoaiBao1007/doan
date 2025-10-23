// File: lib/data/models/address.dart

class Address {
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String postalCode;
  final String country;

  Address({
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.postalCode,
    required this.country,
  });

  // Factory constructor để tạo Address từ JSON (thường dùng khi nhận dữ liệu từ API)
  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      addressLine1: json['addressLine1'] as String? ?? '',
      addressLine2: json['addressLine2'] as String?,
      city: json['city'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      country: json['country'] as String? ?? '',
    );
  }

  // Phương thức để chuyển đổi Address thành JSON (thường dùng khi gửi dữ liệu lên API)
  Map<String, dynamic> toJson() {
    return {
      'addressLine1': addressLine1,
      if (addressLine2 != null && addressLine2!.isNotEmpty) 'addressLine2': addressLine2, // Chỉ thêm nếu có giá trị
      'city': city,
      'postalCode': postalCode,
      'country': country,
    };
  }
}
