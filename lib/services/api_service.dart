// lib/services/api_service.dart

import 'dart:convert'; // Để làm việc với JSON
import 'dart:io'; // Để sử dụngHttpHeaders
import 'package:http/http.dart' as http;

import '../data/models/product.dart'; // Package để thực hiện HTTP requests
 // Import model Product đã định nghĩa

// Lớp này chịu trách nhiệm thực hiện các cuộc gọi API đến backend.
class ApiService {
  // URL cơ sở cho API sản phẩm
  // Đảm bảo rằng máy ảo/thiết bị thật của bạn có thể truy cập được localhost này.
  // Nếu chạy trên thiết bị thật, bạn cần dùng IP của máy tính (ví dụ: http://192.168.1.100:8081)
  static const String _productBaseUrl = "http://172.20.10.9:8081/api/v1"; // << THAY ĐỔI IP NẾU CẦN

  // URL cơ sở cho API xác thực (đăng nhập/đăng ký)
  static const String _authBaseUrl = "http://172.20.10.9:8080/user"; // << THAY ĐỔI IP NẾU CẦN

  // --- API SẢN PHẨM ---
  Future<List<Product>> fetchProducts() async {
    final String endpoint = '/products';
    final Uri requestUri = Uri.parse(_productBaseUrl + endpoint);
    print('Đang gọi API danh sách sản phẩm: $requestUri');

    try {
      final response = await http.get(requestUri);
      if (response.statusCode == 200) {
        final List<dynamic> productJsonList = json.decode(utf8.decode(response.bodyBytes)); // Decode UTF-8
        return productJsonList.map((jsonItem) => Product.fromJson(jsonItem)).toList();
      } else {
        print('Lỗi API fetchProducts - Status: ${response.statusCode}, Body: ${response.body}');
        throw Exception('Không thể tải danh sách sản phẩm. Mã lỗi: ${response.statusCode}');
      }
    } catch (e) {
      print('Lỗi khi gọi API fetchProducts: $e');
      // Ném lại lỗi để tầng trên xử lý, thay vì trả về dữ liệu giả
      rethrow;
    }
  }

  Future<Product> fetchProductDetails(String productId) async {
    final String endpoint = '/products/$productId';
    final Uri requestUri = Uri.parse(_productBaseUrl + endpoint);
    print('Đang gọi API chi tiết sản phẩm: $requestUri');

    try {
      final response = await http.get(requestUri);
      if (response.statusCode == 200) {
        final dynamic productJson = json.decode(utf8.decode(response.bodyBytes)); // Decode UTF-8
        return Product.fromJson(productJson);
      } else {
        print('Lỗi API chi tiết sản phẩm - Status: ${response.statusCode}, Body: ${response.body}');
        throw Exception('Không thể tải chi tiết sản phẩm. Mã lỗi: ${response.statusCode}');
      }
    } catch (e) {
      print('Lỗi khi gọi API fetchProductDetails cho ID $productId: $e');
      // Ném lại lỗi để tầng trên xử lý
      rethrow;
    }
  }

  // --- API XÁC THỰC (AUTH) ---

  // Hàm đăng nhập người dùng
  Future<Map<String, dynamic>> loginUser(String username, String password) async {
    final String endpoint = '/auth/signin';
    final Uri requestUri = Uri.parse(_authBaseUrl + endpoint);
    print('Đang gọi API đăng nhập: $requestUri với username: $username');

    try {
      final response = await http.post(
        requestUri,
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
        },
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      final responseBody = json.decode(utf8.decode(response.bodyBytes)); // Decode UTF-8
      print('Phản hồi API Đăng nhập: Status ${response.statusCode}, Body: $responseBody');

      if (response.statusCode == 200 && responseBody['code'] == 1000) {
        // Đăng nhập thành công, trả về phần result chứa token
        return responseBody['result'] as Map<String, dynamic>;
      } else {
        // Xử lý lỗi từ API (ví dụ: sai thông tin, lỗi server)
        String errorMessage = responseBody['message'] as String? ?? 'Đăng nhập không thành công. Vui lòng thử lại.';
        if (responseBody['code'] != null && responseBody['code'] != 1000) {
          errorMessage = 'Lỗi ${responseBody['code']}: $errorMessage';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Lỗi khi gọi API loginUser: $e');
      // Ném lại lỗi để tầng trên xử lý
      rethrow;
    }
  }

  // Hàm đăng ký người dùng mới
  Future<Map<String, dynamic>> registerUser({
    required String username,
    required String password,
    required String name,
    required String email,
    required String dob, // Định dạng "YYYY-MM-DD"
  }) async {
    final String endpoint = '/users/register';
    final Uri requestUri = Uri.parse(_authBaseUrl + endpoint);
    print('Đang gọi API đăng ký: $requestUri với username: $username');

    try {
      final response = await http.post(
        requestUri,
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
        },
        body: json.encode({
          'username': username,
          'password': password,
          'name': name,
          'email': email,
          'dob': dob,
        }),
      );

      final responseBody = json.decode(utf8.decode(response.bodyBytes)); // Decode UTF-8
      print('Phản hồi API Đăng ký: Status ${response.statusCode}, Body: $responseBody');

      if (response.statusCode == 200 && responseBody['code'] == 1000) {
        // Đăng ký thành công, trả về thông tin người dùng trong 'result'
        return responseBody['result'] as Map<String, dynamic>;
      } else {
        String errorMessage = responseBody['message'] as String? ?? 'Đăng ký không thành công. Vui lòng thử lại.';
        if (responseBody['code'] != null && responseBody['code'] != 1000) {
          errorMessage = 'Lỗi ${responseBody['code']}: $errorMessage';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Lỗi khi gọi API registerUser: $e');
      // Ném lại lỗi để tầng trên xử lý
      rethrow;
    }
  }

// Hàm _getMockProducts đã được loại bỏ.
}
