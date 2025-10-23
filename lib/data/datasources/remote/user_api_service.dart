// File: lib/data/datasources/remote/user_api_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../models/user.dart'; // Import các DTO User đã cập nhật

class UserApiService {
  static const String _ipAddress = "192.168.0.38"; // Hoặc IP máy host của bạn
  static const String _userServicePort = "8080";
  static const String _authBaseUrl = 'http://$_ipAddress:$_userServicePort/user/auth';
  static const String _usersBaseUrl = 'http://$_ipAddress:$_userServicePort/user/users';

  Future<Map<String, String>> _getHeaders({String? token, bool isJsonContent = true}) async {
    final headers = <String, String>{};
    if (isJsonContent) {
      headers['Content-Type'] = 'application/json; charset=UTF-8';
    }
    headers['Accept'] = 'application/json';
    if (token != null && token.isNotEmpty) {
      // API logout của bạn không yêu cầu Bearer token ở header, mà token nằm trong body
      // nên chúng ta sẽ không tự động thêm Bearer token cho request logout ở đây.
      // Tuy nhiên, nếu các API khác cần, nó vẫn sẽ được thêm.
      if (!isJsonContent && token.isNotEmpty) { // Ví dụ cho trường hợp khác
        headers['Authorization'] = 'Bearer $token';
      } else if (isJsonContent && token.isNotEmpty && !(ModalRoute.of(StackTrace.current as BuildContext)!.settings.name == '/user/auth/logout')) {
        // Chỉ thêm Bearer token nếu không phải là request logout
        // Điều này hơi phức tạp, cách tốt hơn là kiểm tra URL hoặc tạo header riêng cho logout
      }
    }
    // Cách đơn giản hơn là không thêm Authorization header tự động trong _getHeaders
    // mà thêm thủ công vào từng request nếu cần.
    // Hoặc, cho API logout, chúng ta sẽ không truyền token vào _getHeaders.
    return headers;
  }

  // Phương thức _getHeaders được điều chỉnh để không tự động thêm Auth header cho mọi request
  // mà chỉ thêm khi được yêu cầu cụ thể (ví dụ: cho getUserProfile)
  Future<Map<String, String>> _getHeadersWithAuth({required String token, bool isJsonContent = true}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (isJsonContent) {
      headers['Content-Type'] = 'application/json; charset=UTF-8';
    }
    headers['Authorization'] = 'Bearer $token';
    return headers;
  }

  Future<Map<String, String>> _getHeadersNoAuth({bool isJsonContent = true}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (isJsonContent) {
      headers['Content-Type'] = 'application/json; charset=UTF-8';
    }
    return headers;
  }


  Future<LoginResult> login(LoginRequest loginRequest) async {
    final uri = Uri.parse('$_authBaseUrl/signin');
    print('UserApiService: Gọi API Đăng nhập - POST $uri');
    try {
      final headers = await _getHeadersNoAuth(); // Đăng nhập không cần token
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(loginRequest.toJson()),
      ).timeout(const Duration(seconds: 20));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('UserApiService: Login Response Status Code - ${response.statusCode}');
      print('UserApiService: Login Response Body - $responseBodyString');

      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      final apiResponse = BackendApiResponse.fromJson(jsonResponse,
              (jsonResult) => LoginResult.fromJson(jsonResult as Map<String, dynamic>));

      if (response.statusCode == 200 && apiResponse.code == 1000 && apiResponse.result != null) {
        return apiResponse.result!;
      } else {
        String errorMessage = _extractErrorMessage(jsonResponse, 'Đăng nhập thất bại. Mã API: ${apiResponse.code}');
        print('UserApiService: Lỗi đăng nhập - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      print('UserApiService: Timeout khi đăng nhập: $e. URI: $uri');
      throw Exception('Không nhận được phản hồi từ máy chủ (timeout). Vui lòng thử lại.');
    } on SocketException catch (e) {
      print('UserApiService: Lỗi SocketException khi đăng nhập: $e. URI: $uri');
      throw Exception('Không thể kết nối đến máy chủ (lỗi mạng). Vui lòng kiểm tra kết nối internet.');
    } on http.ClientException catch (e) {
      print('UserApiService: Lỗi ClientException khi đăng nhập: $e. URI: $uri');
      throw Exception('Lỗi kết nối máy chủ (ClientException): ${e.message}');
    } catch (e) {
      print('UserApiService: Lỗi không xác định khi đăng nhập: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi đăng nhập: $e');
    }
  }

  Future<UserProfile> register(RegisterRequest registerRequest) async {
    final uri = Uri.parse('$_usersBaseUrl/register');
    print('UserApiService: Gọi API Đăng ký - POST $uri');
    try {
      final headers = await _getHeadersNoAuth(); // Đăng ký không cần token
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(registerRequest.toJson()),
      ).timeout(const Duration(seconds: 20));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('UserApiService: Register Response Status Code - ${response.statusCode}');
      print('UserApiService: Register Response Body - $responseBodyString');

      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      final apiResponse = BackendApiResponse.fromJson(jsonResponse,
              (jsonResult) => UserProfile.fromJson(jsonResult as Map<String, dynamic>));

      if (response.statusCode == 200 && apiResponse.code == 1000 && apiResponse.result != null) {
        return apiResponse.result!;
      } else {
        String errorMessage = _extractErrorMessage(jsonResponse, 'Đăng ký thất bại. Mã API: ${apiResponse.code}');
        print('UserApiService: Lỗi đăng ký - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      print('UserApiService: Timeout khi đăng ký: $e. URI: $uri');
      throw Exception('Không nhận được phản hồi từ máy chủ (timeout). Vui lòng thử lại.');
    } on SocketException catch (e) {
      print('UserApiService: Lỗi SocketException khi đăng ký: $e. URI: $uri');
      throw Exception('Không thể kết nối đến máy chủ (lỗi mạng). Vui lòng kiểm tra kết nối internet.');
    } on http.ClientException catch (e) {
      print('UserApiService: Lỗi ClientException khi đăng ký: $e. URI: $uri');
      throw Exception('Lỗi kết nối máy chủ (ClientException): ${e.message}');
    } catch (e) {
      print('UserApiService: Lỗi không xác định khi đăng ký: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi đăng ký: $e');
    }
  }

  Future<UserProfile> getUserProfile(String token) async {
    final uri = Uri.parse('$_usersBaseUrl/myInfo');
    print('UserApiService: Gọi API Lấy Profile - GET $uri');
    try {
      final headers = await _getHeadersWithAuth(token: token, isJsonContent: false); // Cần token
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 20));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('UserApiService: Profile Response Status Code - ${response.statusCode}');
      print('UserApiService: Profile Response Body - $responseBodyString');

      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      final apiResponse = BackendApiResponse.fromJson(jsonResponse,
              (jsonResult) => UserProfile.fromJson(jsonResult as Map<String, dynamic>));

      if (response.statusCode == 200 && apiResponse.code == 1000 && apiResponse.result != null) {
        return apiResponse.result!;
      } else {
        String errorMessage = _extractErrorMessage(jsonResponse, 'Không thể lấy thông tin người dùng. Mã lỗi: ${response.statusCode}, Mã API: ${apiResponse.code}');
        print('UserApiService: Lỗi lấy profile - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      print('UserApiService: Timeout khi lấy profile: $e. URI: $uri');
      throw Exception('Không nhận được phản hồi từ máy chủ (timeout). Vui lòng thử lại.');
    } on SocketException catch (e) {
      print('UserApiService: Lỗi SocketException khi lấy profile: $e. URI: $uri');
      throw Exception('Không thể kết nối đến máy chủ (lỗi mạng). Vui lòng kiểm tra kết nối internet.');
    } on http.ClientException catch (e) {
      print('UserApiService: Lỗi ClientException khi lấy profile: $e. URI: $uri');
      throw Exception('Lỗi kết nối máy chủ (ClientException): ${e.message}');
    } catch (e) {
      print('UserApiService: Lỗi không xác định khi lấy profile: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi lấy profile: $e');
    }
  }

  Future<TokenIntrospectResult> introspectToken(String tokenToIntrospect) async {
    final uri = Uri.parse('$_authBaseUrl/introspect');
    print('UserApiService: Gọi API Introspect Token - POST $uri');
    try {
      final headers = await _getHeadersNoAuth(isJsonContent: true); // API này không cần Bearer token ở header
      final body = jsonEncode({'token': tokenToIntrospect});

      final response = await http.post(uri, headers: headers, body: body).timeout(const Duration(seconds: 20));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('UserApiService: Introspect Token Response Status Code - ${response.statusCode}');
      print('UserApiService: Introspect Token Response Body - $responseBodyString');

      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      final apiResponse = BackendApiResponse.fromJson(jsonResponse,
              (jsonResult) => TokenIntrospectResult.fromJson(jsonResult as Map<String, dynamic>));

      if (response.statusCode == 200 && apiResponse.code == 1000 && apiResponse.result != null) {
        return apiResponse.result!;
      } else {
        if (apiResponse.result != null) return apiResponse.result!;
        String errorMessage = _extractErrorMessage(jsonResponse, 'Không thể kiểm tra token. Mã API: ${apiResponse.code}');
        print('UserApiService: Lỗi introspect token - $errorMessage');
        return TokenIntrospectResult(valid: false);
      }
    } on TimeoutException catch (e) {
      print('UserApiService: Timeout khi introspect token: $e. URI: $uri');
      return TokenIntrospectResult(valid: false);
    } on SocketException catch (e) {
      print('UserApiService: Lỗi SocketException khi introspect token: $e. URI: $uri');
      return TokenIntrospectResult(valid: false);
    } on http.ClientException catch (e) {
      print('UserApiService: Lỗi ClientException khi introspect token: $e. URI: $uri');
      return TokenIntrospectResult(valid: false);
    } catch (e) {
      print('UserApiService: Lỗi không xác định khi introspect token: $e');
      return TokenIntrospectResult(valid: false);
    }
  }

  // --- THÊM PHƯƠNG THỨC ĐĂNG XUẤT ---
  Future<BackendApiResponse<void>> logoutUser(String tokenToInvalidate) async {
    final uri = Uri.parse('$_authBaseUrl/logout');
    print('UserApiService: Gọi API Đăng xuất - POST $uri');
    try {
      // API logout của bạn yêu cầu token trong body, không phải header Authorization
      final headers = await _getHeadersNoAuth(isJsonContent: true);
      final body = jsonEncode({'token': tokenToInvalidate});

      final response = await http.post(
        uri,
        headers: headers,
        body: body,
      ).timeout(const Duration(seconds: 15));

      final responseBodyString = utf8.decode(response.bodyBytes);
      print('UserApiService: Logout Response Status Code - ${response.statusCode}');
      print('UserApiService: Logout Response Body - $responseBodyString');

      final Map<String, dynamic> jsonResponse = jsonDecode(responseBodyString);
      // API logout của bạn chỉ trả về {"code": 1000} khi thành công, không có trường "result" cụ thể.
      // Chúng ta sẽ dùng BackendApiResponse<void> và không cần fromJsonT.
      final apiResponse = BackendApiResponse<void>.fromJson(jsonResponse, null);


      if (response.statusCode == 200 && apiResponse.code == 1000) {
        print('UserApiService: Đăng xuất phía server thành công.');
        return apiResponse; // Trả về BackendApiResponse (result sẽ là null)
      } else {
        String errorMessage = _extractErrorMessage(jsonResponse, 'Đăng xuất phía server thất bại. Mã API: ${apiResponse.code}');
        print('UserApiService: Lỗi đăng xuất server - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException catch (e) {
      print('UserApiService: Timeout khi đăng xuất: $e. URI: $uri');
      throw Exception('Không nhận được phản hồi từ máy chủ khi đăng xuất (timeout).');
    } on SocketException catch (e) {
      print('UserApiService: Lỗi SocketException khi đăng xuất: $e. URI: $uri');
      throw Exception('Không thể kết nối đến máy chủ khi đăng xuất (lỗi mạng).');
    } on http.ClientException catch (e) {
      print('UserApiService: Lỗi ClientException khi đăng xuất: $e. URI: $uri');
      throw Exception('Lỗi kết nối máy chủ khi đăng xuất (ClientException): ${e.message}');
    } catch (e) {
      print('UserApiService: Lỗi không xác định khi đăng xuất: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi đăng xuất: $e');
    }
  }


  String _extractErrorMessage(Map<String, dynamic> jsonResponse, String defaultMessage) {
    if (jsonResponse.containsKey('message') && jsonResponse['message'] != null && (jsonResponse['message'] as String).isNotEmpty) {
      return jsonResponse['message'] as String;
    }
    if (jsonResponse.containsKey('result') &&
        jsonResponse['result'] is Map &&
        (jsonResponse['result'] as Map).containsKey('error') &&
        (jsonResponse['result']['error'] != null) &&
        ((jsonResponse['result']['error'] as String).isNotEmpty) ) {
      return (jsonResponse['result']['error'] as String);
    }
    if (jsonResponse.containsKey('result') && jsonResponse['result'] is String && (jsonResponse['result'] as String).isNotEmpty) {
      return jsonResponse['result'] as String;
    }
    return defaultMessage;
  }
}
