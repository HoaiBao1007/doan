  // File: lib/data/datasources/remote/category_api_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../models/category.dart'; // Import model Category

class CategoryApiService {
  // Sử dụng IP và Port từ ProductApiService hoặc định nghĩa lại nếu khác
  static const String _ipAddress = "192.168.0.38"; // Đảm bảo IP này đúng với backend của bạn
  static const String _port = "8081"; // Port của Category service
  static const String _baseUrl = 'http://$_ipAddress:$_port/api/v1/categories';

  Future<Map<String, String>> _getAuthenticatedHeaders(String token) async {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<Category>> getAllCategories(String token) async {
    final uri = Uri.parse(_baseUrl);
    print('CategoryApiService: Gọi API Lấy Danh Sách Danh Mục - GET $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('CategoryApiService: Get All Categories Response Status Code - ${response.statusCode}');

      if (response.statusCode == 200) {
        if (responseBodyString.isEmpty) {
          print('CategoryApiService: Response body rỗng khi lấy danh sách danh mục.');
          return [];
        }
        final List<dynamic> jsonList = jsonDecode(responseBodyString);
        return jsonList.map((jsonCategory) => Category.fromJson(jsonCategory as Map<String, dynamic>)).toList();
      } else {
        String errorMessage = 'Không thể lấy danh sách danh mục (Mã: ${response.statusCode}).';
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
        print('CategoryApiService: Lỗi lấy danh sách danh mục - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ khi lấy danh sách danh mục.');
    } on SocketException {
      throw Exception('Lỗi kết nối mạng khi lấy danh sách danh mục.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối đến máy chủ (ClientException): ${e.message}');
    } catch (e) {
      print('CategoryApiService: Lỗi không mong muốn khi lấy danh sách danh mục: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn: $e');
    }
  }
}