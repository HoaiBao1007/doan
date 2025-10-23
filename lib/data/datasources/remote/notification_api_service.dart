// File: lib/data/datasources/remote/notification_api_service.dart
import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../models/app_notification.dart'; // Đảm bảo đường dẫn này đúng

class NotificationApiService {
  static const String _ipAddress = "192.168.0.38"; // IP của backend, kiểm tra lại
  static const String _port = "8085";
  static const String _baseUrl = 'http://$_ipAddress:$_port/notifications';

  Future<Map<String, String>> _getAuthenticatedHeaders(String token) async {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<AppNotification>> getUserNotifications(String userId, String token) async {
    final uri = Uri.parse('$_baseUrl/$userId');
    print('NotificationApiService: Gọi API Lấy Danh Sách Thông Báo cho User ID $userId - GET $uri');

    // Khai báo responseBodyString ở đây để nó có phạm vi rộng hơn
    String responseBodyString = '';

    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));

      responseBodyString = utf8.decode(response.bodyBytes); // Gán giá trị ở đây
      print('NotificationApiService: Get User Notifications Response Status Code - ${response.statusCode}');
      // print('NotificationApiService: RAW Response Body ---->\n$responseBodyString\n<---- END RAW');

      if (response.statusCode == 200) {
        if (responseBodyString.isEmpty) {
          print('NotificationApiService: Response body rỗng khi lấy danh sách thông báo.');
          return [];
        }

        final dynamic decodedResponse = jsonDecode(responseBodyString);

        if (decodedResponse is List) {
          final List<dynamic> jsonList = decodedResponse;
          return jsonList
              .map((jsonNotification) =>
              AppNotification.fromJson(jsonNotification as Map<String, dynamic>))
              .toList();
        } else if (decodedResponse is Map<String, dynamic>) {
          print('NotificationApiService: API trả về một Object (Map) với status 200. Body: $responseBodyString');
          if (decodedResponse.containsKey('content') && decodedResponse['content'] is List) {
            final List<dynamic> jsonList = decodedResponse['content'];
            return jsonList.map((json) => AppNotification.fromJson(json as Map<String, dynamic>)).toList();
          } else if (decodedResponse.containsKey('data') && decodedResponse['data'] is List) {
            final List<dynamic> jsonList = decodedResponse['data'];
            return jsonList.map((json) => AppNotification.fromJson(json as Map<String, dynamic>)).toList();
          } else if (decodedResponse.containsKey('notifications') && decodedResponse['notifications'] is List) {
            final List<dynamic> jsonList = decodedResponse['notifications'];
            return jsonList.map((json) => AppNotification.fromJson(json as Map<String, dynamic>)).toList();
          } else if (decodedResponse.containsKey('result') && decodedResponse['result'] is List) {
            final List<dynamic> jsonList = decodedResponse['result'];
            return jsonList.map((json) => AppNotification.fromJson(json as Map<String, dynamic>)).toList();
          } else if (decodedResponse.isEmpty) {
            print('NotificationApiService: API trả về một Map rỗng, coi như không có thông báo.');
            return [];
          } else {
            print('NotificationApiService: Cấu trúc Map không mong đợi: $decodedResponse');
            throw Exception('Cấu trúc response JSON không mong đợi từ API (đã nhận Map không xác định).');
          }
        } else {
          throw FormatException('Dữ liệu trả về từ API không phải là List hoặc Map JSON hợp lệ.');
        }
      } else {
        String errorMessage = 'Không thể lấy danh sách thông báo (Mã: ${response.statusCode}).';
        if (responseBodyString.isNotEmpty) { // responseBodyString giờ đã có thể truy cập ở đây
          errorMessage += ' Body: $responseBodyString';
        }
        print('NotificationApiService: Lỗi lấy danh sách thông báo - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ khi lấy thông báo.');
    } on SocketException {
      throw Exception('Lỗi kết nối mạng khi lấy thông báo. Vui lòng kiểm tra kết nối internet.');
    } on FormatException catch (e) {
      // Bây giờ responseBodyString có thể được sử dụng ở đây nếu nó đã được gán giá trị
      print('NotificationApiService: Lỗi parse JSON khi lấy danh sách thông báo: $e. Body (nếu có): $responseBodyString');
      throw Exception('Dữ liệu trả về từ server không đúng định dạng JSON.');
    } catch (e) {
      print('NotificationApiService: Lỗi không mong muốn khi lấy thông báo: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi lấy thông báo: $e');
    }
  }

  Future<bool> markNotificationAsRead(int notificationId, String token) async {
    final uri = Uri.parse('$_baseUrl/$notificationId/read');
    print('NotificationApiService: Gọi API Đánh Dấu Thông Báo Đã Đọc ID $notificationId - PATCH $uri');
    try {
      final headers = await _getAuthenticatedHeaders(token);
      final response = await http.patch(uri, headers: headers).timeout(const Duration(seconds: 30));

      print('NotificationApiService: Mark Notification As Read Response Status Code - ${response.statusCode}');

      if (response.statusCode == 204) { // No Content
        return true;
      } else {
        String errorMessage = 'Không thể đánh dấu thông báo đã đọc (Mã: ${response.statusCode}).';
        String responseBody = ''; // Khai báo để sử dụng trong khối catch nếu cần
        try {
          responseBody = utf8.decode(response.bodyBytes);
          if(responseBody.isNotEmpty) errorMessage += ' Body: $responseBody';
        } catch (_) {
          // Bỏ qua nếu không decode được body
        }
        print('NotificationApiService: Lỗi đánh dấu thông báo đã đọc - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ khi đánh dấu thông báo.');
    } on SocketException {
      throw Exception('Lỗi kết nối mạng khi đánh dấu thông báo.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối đến máy chủ (ClientException) khi đánh dấu thông báo: ${e.message}');
    } catch (e) {
      print('NotificationApiService: Lỗi không mong muốn khi đánh dấu thông báo: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi đánh dấu thông báo: $e');
    }
  }
}
