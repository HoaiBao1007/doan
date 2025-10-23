// File: lib/data/datasources/remote/order_api_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../models/order.dart';
import '../../models/create_order_request.dart';

class OrderApiService {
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

  Future<Order> createOrder(String token, CreateOrderRequest request) async {
    final uri = Uri.parse(_baseUrl);
    print('OrderApiService: Gọi API Tạo Đơn Hàng - POST $uri');
    print('OrderApiService: Request Body: ${jsonEncode(request.toJson())}');
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(request.toJson()),
      ).timeout(const Duration(seconds: 45));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('OrderApiService: Create Order Response Status Code - ${response.statusCode}');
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
// ... các phương thức API khác cho Order nếu có
}
