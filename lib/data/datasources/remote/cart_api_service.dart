// File: lib/data/datasources/remote/cart_api_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../models/cart.dart';
import '../../models/user.dart'; // Assuming BackendApiResponse is here

class CartApiService {
  // TODO: Move IP address and port to a configuration file or environment variables
  static const String _ipAddress = "192.168.0.38"; // Hoặc IP máy host của bạn
  static const String _cartServicePort = "8082";
  static const String _baseUrl = 'http://$_ipAddress:$_cartServicePort/api/v1/carts';

  Future<Map<String, String>> _getAuthenticatedHeaders(String token, {bool isJsonContent = true}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    if (isJsonContent) {
      headers['Content-Type'] = 'application/json; charset=UTF-8';
    }
    return headers;
  }

  Future<String> initCartForCurrentUser(String token) async {
    final uri = Uri.parse('$_baseUrl/init');
    print('CartApiService: Gọi API Khởi tạo Giỏ hàng - POST $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token, isJsonContent: false);
      final response = await http.post(uri, headers: headers).timeout(const Duration(seconds: 15));
      final responseBodyString = utf8.decode(response.bodyBytes);
      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      final apiResponse = BackendApiResponse<String>.fromJson(jsonResponse, (jsonResult) => jsonResult as String);
      if (response.statusCode == 200 && apiResponse.code == 200 && apiResponse.result != null && apiResponse.result!.isNotEmpty) {
        return apiResponse.result!;
      } else {
        String errorMessage = apiResponse.message ?? 'Không thể khởi tạo giỏ hàng. Mã API: ${apiResponse.code}';
        if(response.statusCode != 200) errorMessage = 'Lỗi server khi khởi tạo giỏ hàng: ${response.statusCode}. Body: $responseBodyString';
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      throw Exception('Không nhận được phản hồi từ máy chủ (timeout) khi khởi tạo giỏ: $e.');
    } on SocketException catch (e) {
      throw Exception('Không thể kết nối đến máy chủ (lỗi mạng) khi khởi tạo giỏ: $e.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối máy chủ (ClientException) khi khởi tạo giỏ: ${e.message}');
    } catch (e) {
      throw Exception('Đã xảy ra lỗi không mong muốn khi khởi tạo giỏ hàng: $e');
    }
  }

  Future<Cart> addItemToCart(String token, AddToCartRequest request) async {
    final uri = Uri.parse('$_baseUrl/my-cart/items');
    print('CartApiService: Gọi API Thêm vào Giỏ hàng - POST $uri, Body: ${jsonEncode(request.toJson())}');
    try {
      final headers = await _getAuthenticatedHeaders(token, isJsonContent: true);
      final response = await http.post(uri, headers: headers, body: jsonEncode(request.toJson())).timeout(const Duration(seconds: 20));
      final responseBodyString = utf8.decode(response.bodyBytes);
      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      final apiResponse = BackendApiResponse.fromJson(jsonResponse, (jsonResult) => Cart.fromJson(jsonResult as Map<String, dynamic>));
      if ((response.statusCode == 201 || response.statusCode == 200) && apiResponse.code == 201 && apiResponse.result != null) {
        return apiResponse.result!;
      } else {
        String errorMessage = apiResponse.message ?? 'Không thể thêm sản phẩm. Mã API: ${apiResponse.code}';
        if(response.statusCode != 201 && response.statusCode != 200) errorMessage = 'Lỗi server khi thêm sản phẩm: ${response.statusCode}. Body: $responseBodyString';
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      throw Exception('Không nhận được phản hồi từ máy chủ (timeout) khi thêm sản phẩm: $e.');
    } on SocketException catch (e) {
      throw Exception('Không thể kết nối đến máy chủ (lỗi mạng) khi thêm sản phẩm: $e.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối máy chủ (ClientException) khi thêm sản phẩm: ${e.message}');
    } catch (e) {
      throw Exception('Đã xảy ra lỗi không mong muốn khi thêm sản phẩm: $e');
    }
  }

  Future<Cart> getMyCart(String token) async {
    final uri = Uri.parse('$_baseUrl/my-cart');
    print('CartApiService: Gọi API Lấy Giỏ hàng - GET $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token, isJsonContent: false);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
      final responseBodyString = utf8.decode(response.bodyBytes);
      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      final apiResponse = BackendApiResponse.fromJson(jsonResponse, (jsonResult) => Cart.fromJson(jsonResult as Map<String, dynamic>));
      if (response.statusCode == 200 && apiResponse.code == 200 && apiResponse.result != null) {
        return apiResponse.result!;
      } else {
        String errorMessage = apiResponse.message ?? 'Không thể lấy thông tin giỏ hàng. Mã API: ${apiResponse.code}';
        if(response.statusCode != 200) errorMessage = 'Lỗi server khi lấy giỏ hàng: ${response.statusCode}. Body: $responseBodyString';
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      throw Exception('Không nhận được phản hồi từ máy chủ (timeout) khi lấy giỏ hàng: $e.');
    } on SocketException catch (e) {
      throw Exception('Không thể kết nối đến máy chủ (lỗi mạng) khi lấy giỏ hàng: $e.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối máy chủ (ClientException) khi lấy giỏ hàng: ${e.message}');
    } catch (e) {
      throw Exception('Đã xảy ra lỗi không mong muốn khi lấy giỏ hàng: $e');
    }
  }

  // SỬA Ở ĐÂY: Dùng productId thay vì cartItemId
  Future<Cart> removeItemFromCart(String token, String productId) async {
    final uri = Uri.parse('$_baseUrl/my-cart/items/$productId'); // Dùng productId trong URL
    print('CartApiService: Gọi API Xóa Sản phẩm khỏi Giỏ hàng (dùng productId) - DELETE $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token, isJsonContent: false);
      final response = await http.delete(uri, headers: headers).timeout(const Duration(seconds: 15));
      final responseBodyString = utf8.decode(response.bodyBytes);
      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      final apiResponse = BackendApiResponse.fromJson(jsonResponse, (jsonResult) => Cart.fromJson(jsonResult as Map<String, dynamic>));
      if (response.statusCode == 200 && apiResponse.code == 200 && apiResponse.result != null) {
        return apiResponse.result!;
      } else {
        String errorMessage = apiResponse.message ?? 'Không thể xóa sản phẩm. Mã API: ${apiResponse.code}';
        if(response.statusCode != 200) errorMessage = 'Lỗi server khi xóa sản phẩm: ${response.statusCode}. Body: $responseBodyString';
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      throw Exception('Không nhận được phản hồi từ máy chủ (timeout) khi xóa sản phẩm: $e.');
    } on SocketException catch (e) {
      throw Exception('Không thể kết nối đến máy chủ (lỗi mạng) khi xóa sản phẩm: $e.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối máy chủ (ClientException) khi xóa sản phẩm: ${e.message}');
    } catch (e) {
      throw Exception('Đã xảy ra lỗi không mong muốn khi xóa sản phẩm: $e');
    }
  }

  Future<void> clearMyCart(String token) async {
    final uri = Uri.parse('$_baseUrl/my-cart');
    print('CartApiService: Gọi API Xóa Toàn Bộ Giỏ hàng - DELETE $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token, isJsonContent: false);
      final response = await http.delete(uri, headers: headers).timeout(const Duration(seconds: 15));
      final responseBodyString = utf8.decode(response.bodyBytes);
      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      if (response.statusCode == 200 && jsonResponse['code'] == 200) {
        return;
      } else {
        String errorMessage = jsonResponse['message'] as String? ?? 'Không thể xóa toàn bộ giỏ hàng. Mã API: ${jsonResponse['code']}';
        if(response.statusCode != 200) errorMessage = 'Lỗi server khi xóa toàn bộ giỏ hàng: ${response.statusCode}. Body: $responseBodyString';
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      throw Exception('Không nhận được phản hồi từ máy chủ (timeout) khi xóa toàn bộ giỏ hàng: $e.');
    } on SocketException catch (e) {
      throw Exception('Không thể kết nối đến máy chủ (lỗi mạng) khi xóa toàn bộ giỏ hàng: $e.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối máy chủ (ClientException) khi xóa toàn bộ giỏ hàng: ${e.message}');
    } catch (e) {
      throw Exception('Đã xảy ra lỗi không mong muốn khi xóa toàn bộ giỏ hàng: $e');
    }
  }

  // SỬA Ở ĐÂY: Dùng productId thay vì cartItemId
  Future<Cart> updateCartItemQuantity(String token, String productId, int newQuantity) async {
    final uri = Uri.parse('$_baseUrl/my-cart/items/$productId?quantity=$newQuantity'); // Dùng productId trong URL
    print('CartApiService: Gọi API Cập nhật Số lượng (dùng productId) - PUT $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token, isJsonContent: false);
      final response = await http.put(uri, headers: headers).timeout(const Duration(seconds: 15));
      final responseBodyString = utf8.decode(response.bodyBytes);
      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      final apiResponse = BackendApiResponse.fromJson(jsonResponse, (jsonResult) => Cart.fromJson(jsonResult as Map<String, dynamic>));
      if (response.statusCode == 200 && apiResponse.code == 200 && apiResponse.result != null) {
        return apiResponse.result!;
      } else {
        String errorMessage = apiResponse.message ?? 'Không thể cập nhật số lượng. Mã API: ${apiResponse.code}';
        if(response.statusCode != 200) errorMessage = 'Lỗi server khi cập nhật số lượng: ${response.statusCode}. Body: $responseBodyString';
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      throw Exception('Không nhận được phản hồi từ máy chủ (timeout) khi cập nhật số lượng: $e.');
    } on SocketException catch (e) {
      throw Exception('Không thể kết nối đến máy chủ (lỗi mạng) khi cập nhật số lượng: $e.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối máy chủ (ClientException) khi cập nhật số lượng: ${e.message}');
    } catch (e) {
      throw Exception('Đã xảy ra lỗi không mong muốn khi cập nhật số lượng: $e');
    }
  }
}
