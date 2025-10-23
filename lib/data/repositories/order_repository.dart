// File: lib/data/repositories/order_repository.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/order.dart';
import '../models/create_order_request.dart'; // Giữ lại nếu file này vẫn còn phương thức createOrder

class OrderApiRepository {
  static const String _ipAddress = "192.168.0.38"; // TODO: Cấu hình IP
  static const String _orderServicePort = "8083";
  static const String _baseUrl = 'http://$_ipAddress:$_orderServicePort/api/v1/orders';

  Future<Map<String, String>> _getAuthenticatedHeaders(String token) async {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    };
  }

  // Giữ nguyên phương thức createOrder nếu có
  Future<Order> createOrder(String token, CreateOrderRequest request) async {
    final uri = Uri.parse(_baseUrl);
    print('OrderApiRepository: Gọi API Tạo Đơn Hàng - POST $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(request.toJson()),
      ).timeout(const Duration(seconds: 45));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('OrderApiRepository: Create Order Response Status Code - ${response.statusCode}');
      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (jsonResponse.containsKey('id') && jsonResponse.containsKey('items')) {
          return Order.fromJson(jsonResponse);
        } else if (jsonResponse.containsKey('result') && jsonResponse['result'] is Map<String,dynamic>){
          return Order.fromJson(jsonResponse['result'] as Map<String,dynamic>);
        } else {
          throw Exception('Cấu trúc response không mong đợi từ API tạo đơn hàng.');
        }
      } else {
        String errorMessage = jsonResponse['message'] as String? ?? 'Không thể tạo đơn hàng.';
        if (jsonResponse.containsKey('code')) {
          errorMessage += ' Mã lỗi API: ${jsonResponse['code']}';
        }
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ khi tạo đơn hàng.');
    } on SocketException {
      throw Exception('Lỗi kết nối mạng khi tạo đơn hàng.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối đến máy chủ (ClientException): ${e.message}');
    } catch (e) {
      throw Exception('Đã xảy ra lỗi không mong muốn khi tạo đơn hàng: $e');
    }
  }

  // SỬA ĐỔI PHƯƠNG THỨC NÀY: đổi tên tham số thành username và sử dụng nó trong URI
  Future<List<Order>> getMyOrders(String token, String username) async { // ĐỔI userId thành username
    final uri = Uri.parse('$_baseUrl/user/$username'); // SỬ DỤNG username TRONG URI
    print('OrderApiRepository: Gọi API Lấy Danh Sách Đơn Hàng cho username: $username - GET $uri'); // Cập nhật log
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('OrderApiRepository: Get My Orders Response Status Code - ${response.statusCode}');
      // print('OrderApiRepository: Get My Orders RAW Response Body ---->\n$responseBodyString\n<---- RAW Response Body END'); // Bỏ comment nếu cần debug sâu

      if (response.statusCode == 200) {
        if (responseBodyString.isEmpty) {
          print('OrderApiRepository: Response body rỗng khi lấy danh sách đơn hàng.');
          return [];
        }
        if (!responseBodyString.trim().startsWith('[') && !responseBodyString.trim().startsWith('{')) {
          print('OrderApiRepository: Response body không phải là JSON hợp lệ: $responseBodyString');
          throw FormatException('Dữ liệu trả về từ API không phải là JSON hợp lệ.');
        }

        final decodedResponse = jsonDecode(responseBodyString);

        if (decodedResponse is List) {
          final List<dynamic> jsonList = decodedResponse;
          return jsonList.map((jsonOrder) => Order.fromJson(jsonOrder as Map<String, dynamic>)).toList();
        } else if (decodedResponse is Map<String, dynamic> && decodedResponse.containsKey('result') && decodedResponse['result'] is List) {
          final List<dynamic> jsonList = decodedResponse['result'];
          return jsonList.map((jsonOrder) => Order.fromJson(jsonOrder as Map<String, dynamic>)).toList();
        } else if (decodedResponse is Map<String, dynamic> && decodedResponse.containsKey('content') && decodedResponse['content'] is List) {
          final List<dynamic> jsonList = decodedResponse['content'];
          return jsonList.map((jsonOrder) => Order.fromJson(jsonOrder as Map<String, dynamic>)).toList();
        } else {
          print('OrderApiRepository: Cấu trúc response JSON không mong đợi: $responseBodyString');
          throw Exception('Cấu trúc response JSON không mong đợi từ API lấy danh sách đơn hàng.');
        }
      } else {
        String errorMessage = 'Không thể lấy danh sách đơn hàng (Mã: ${response.statusCode}).';
        if (responseBodyString.isNotEmpty && responseBodyString.trim().startsWith('{')) {
          try {
            final Map<String, dynamic> jsonError = jsonDecode(responseBodyString);
            errorMessage = jsonError['message'] as String? ?? errorMessage;
            if (jsonError.containsKey('code')) {
              errorMessage += ' Mã lỗi API: ${jsonError['code']}';
            }
          } catch(e) {
            errorMessage = 'Lỗi server: ${response.statusCode}. Chi tiết: $responseBodyString';
          }
        } else if (responseBodyString.isNotEmpty) {
          errorMessage = 'Lỗi server: ${response.statusCode}. Chi tiết: $responseBodyString';
        }
        print('OrderApiRepository: Lỗi lấy danh sách đơn hàng - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ khi lấy danh sách đơn hàng.');
    } on SocketException {
      throw Exception('Lỗi kết nối mạng khi lấy danh sách đơn hàng. Vui lòng kiểm tra kết nối internet.');
    } on FormatException catch(e) {
      print('OrderApiRepository: Lỗi parse JSON khi lấy danh sách đơn hàng: $e');
      throw Exception('Dữ liệu trả về từ server không đúng định dạng.');
    }
    catch (e) {
      print('OrderApiRepository: Lỗi không mong muốn khi lấy danh sách đơn hàng: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn: $e');
    }
  }

  // Giữ nguyên phương thức getOrderDetail nếu có
  Future<Order> getOrderDetail(String token, int orderId) async {
    final uri = Uri.parse('$_baseUrl/$orderId');
    print('OrderApiRepository: Gọi API Lấy Chi Tiết Đơn Hàng - GET $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 20));
      final responseBodyString = utf8.decode(response.bodyBytes);
      print('OrderApiRepository: Get Order Detail Response Status Code - ${response.statusCode}');
      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);

      if (response.statusCode == 200) {
        if (jsonResponse.containsKey('id') && jsonResponse.containsKey('items')) {
          return Order.fromJson(jsonResponse);
        } else if (jsonResponse.containsKey('result') && jsonResponse['result'] is Map<String,dynamic>){
          return Order.fromJson(jsonResponse['result'] as Map<String,dynamic>);
        } else {
          throw Exception('Cấu trúc response không mong đợi từ API lấy chi tiết đơn hàng.');
        }
      } else {
        String errorMessage = jsonResponse['message'] as String? ?? 'Không thể lấy chi tiết đơn hàng.';
        if (jsonResponse.containsKey('code')) {
          errorMessage += ' Mã lỗi API: ${jsonResponse['code']}';
        }
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ khi lấy chi tiết đơn hàng.');
    } on SocketException {
      throw Exception('Lỗi kết nối mạng khi lấy chi tiết đơn hàng.');
    } catch (e) {
      print('OrderApiRepository: Lỗi không mong muốn khi lấy chi tiết đơn hàng: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn: $e');
    }
  }
}