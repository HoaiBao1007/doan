// File: lib/data/datasources/remote/product_api_service.dart
import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:hyper_buy/config/env.dart';
import '../../models/product.dart';
import '../../config/env.dart'; // Đảm bảo đường dẫn này đúng với vị trí của env.dart

class ProductApiService {
  // Sử dụng biến final thay vì const để hỗ trợ String.fromEnvironment
  static final String _baseUrl = Env.apiBaseUrl;

  ProductApiService() {
    print('ProductApiService: Khởi tạo với Base URL - $_baseUrl');
  }

  Future<Map<String, String>> _getHeaders({String? token}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<ProductListApiResponse> getAllProductsApiResponse({
    int page = 0,
    int size = 10,
    String? sortBy,
    String? sortDir,
    String? token,
  }) async {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };
    if (sortBy != null && sortDir != null) {
      queryParameters['sort'] = '$sortBy,$sortDir';
    } else if (sortBy != null) {
      queryParameters['sort'] = sortBy;
    }

    final uri = Uri.parse('$_baseUrl/products').replace(queryParameters: queryParameters);
    print('ProductApiService: Base URL - $_baseUrl');
    print('ProductApiService: Gọi API Lấy Tất Cả Sản Phẩm - GET $uri');

    try {
      final headers = await _getHeaders(token: token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));
      final responseBodyString = utf8.decode(response.bodyBytes);
      print('ProductApiService: Get All Products Response Status Code - ${response.statusCode}');

      if (response.statusCode == 200) {
        if (responseBodyString.isEmpty) {
          print('ProductApiService: Response body rỗng khi lấy tất cả sản phẩm.');
          return ProductListApiResponse.empty();
        }
        final Map<String, dynamic> responseData = jsonDecode(responseBodyString);
        return ProductListApiResponse.fromJson(responseData);
      } else {
        String errorMessage = 'Không thể tải danh sách sản phẩm (Mã: ${response.statusCode}). Body: $responseBodyString';
        print('ProductApiService: Lỗi lấy tất cả sản phẩm - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ khi lấy sản phẩm.');
    } on SocketException {
      throw Exception('Không thể kết nối đến máy chủ. Vui lòng kiểm tra kết nối mạng hoặc server.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối đến máy chủ (ClientException): ${e.message}');
    } catch (e) {
      print('ProductApiService: Lỗi không mong muốn khi lấy tất cả sản phẩm: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi lấy tất cả sản phẩm: $e');
    }
  }

  Future<Product> getProductById(int productId, {String? token}) async {
    final uri = Uri.parse('$_baseUrl/products/$productId');
    print('ProductApiService: Base URL - $_baseUrl');
    print('ProductApiService: Gọi API Lấy Sản Phẩm Theo ID $productId - GET $uri');
    try {
      final headers = await _getHeaders(token: token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));
      final responseBodyString = utf8.decode(response.bodyBytes);
      print('ProductApiService: Get Product By ID Response Status Code - ${response.statusCode}');

      if (response.statusCode == 200) {
        if (responseBodyString.isEmpty) {
          print('ProductApiService: Response body rỗng khi lấy sản phẩm ID $productId.');
          throw Exception('Không tìm thấy dữ liệu cho sản phẩm ID $productId.');
        }
        final Map<String, dynamic> responseData = jsonDecode(responseBodyString);
        return Product.fromJson(responseData);
      } else if (response.statusCode == 404) {
        throw Exception('Sản phẩm với ID $productId không tìm thấy.');
      } else {
        String errorMessage = 'Không thể tải chi tiết sản phẩm (Mã: ${response.statusCode}). Body: $responseBodyString';
        print('ProductApiService: Lỗi lấy sản phẩm ID $productId - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ khi lấy chi tiết sản phẩm.');
    } on SocketException {
      throw Exception('Không thể kết nối đến máy chủ. Vui lòng kiểm tra kết nối mạng hoặc server.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối đến máy chủ (ClientException): ${e.message}');
    } catch (e) {
      print('ProductApiService: Lỗi không mong muốn khi lấy sản phẩm ID $productId: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi lấy sản phẩm ID $productId: $e');
    }
  }

  Future<ProductListApiResponse> getProductsByCategoryIdApiResponse({
    required int categoryId,
    int page = 0,
    int size = 10,
    String? sort,
    String? token,
  }) async {
    final queryParameters = <String, String>{
      'categoryId': categoryId.toString(),
      'page': page.toString(),
      'size': size.toString(),
    };
    if (sort != null && sort.isNotEmpty) {
      queryParameters['sort'] = sort;
    }

    final uri = Uri.parse('$_baseUrl/products').replace(queryParameters: queryParameters);
    print('ProductApiService: Base URL - $_baseUrl');
    print('ProductApiService: Gọi API Lấy Sản Phẩm Theo Danh Mục ID $categoryId - GET $uri');

    try {
      final headers = await _getHeaders(token: token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));
      final responseBodyString = utf8.decode(response.bodyBytes);
      print('ProductApiService: Get Products By Category ID Response Status Code - ${response.statusCode}');

      if (response.statusCode == 200) {
        if (responseBodyString.isEmpty) {
          print('ProductApiService: Response body rỗng khi lấy SP theo category ID $categoryId.');
          return ProductListApiResponse.empty();
        }
        final Map<String, dynamic> responseData = jsonDecode(responseBodyString);
        return ProductListApiResponse.fromJson(responseData);
      } else {
        String errorMessage = 'Không thể tải SP theo danh mục (Mã: ${response.statusCode}). Body: $responseBodyString';
        print('ProductApiService: Lỗi lấy SP theo category ID $categoryId - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ khi lấy SP theo danh mục.');
    } on SocketException {
      throw Exception('Không thể kết nối đến máy chủ. Vui lòng kiểm tra kết nối mạng hoặc server.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối đến máy chủ (ClientException) khi lấy SP theo danh mục: ${e.message}');
    } catch (e) {
      print('ProductApiService: Lỗi không mong muốn khi lấy SP theo category ID $categoryId: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi lấy SP theo category ID $categoryId: $e');
    }
  }

  Future<ProductListApiResponse> searchProducts({
    String? keyword,
    double? minPrice,
    double? maxPrice,
    int page = 0,
    int size = 10,
    String? sort,
    String? token,
  }) async {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };

    if (keyword != null && keyword.isNotEmpty) {
      queryParameters['q'] = keyword;
    }
    if (minPrice != null) {
      queryParameters['minPrice'] = minPrice.toStringAsFixed(0);
    }
    if (maxPrice != null) {
      queryParameters['maxPrice'] = maxPrice.toStringAsFixed(0);
    }
    if (sort != null && sort.isNotEmpty) {
      queryParameters['sort'] = sort;
    }

    final uri = Uri.parse('$_baseUrl/products').replace(queryParameters: queryParameters);
    print('ProductApiService: Base URL - $_baseUrl');
    print('ProductApiService: Gọi API Tìm Kiếm Sản Phẩm - GET $uri');

    try {
      final headers = await _getHeaders(token: token);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 30));
      final responseBodyString = utf8.decode(response.bodyBytes);
      print('ProductApiService: Search Products Response Status Code - ${response.statusCode}');

      if (response.statusCode == 200) {
        if (responseBodyString.isEmpty) {
          print('ProductApiService: Response body rỗng khi tìm kiếm sản phẩm.');
          return ProductListApiResponse.empty();
        }
        final Map<String, dynamic> responseData = jsonDecode(responseBodyString);
        return ProductListApiResponse.fromJson(responseData);
      } else {
        String errorMessage = 'Không thể tìm kiếm sản phẩm (Mã: ${response.statusCode}). Body: $responseBodyString';
        print('ProductApiService: Lỗi tìm kiếm sản phẩm - $errorMessage');
        throw Exception(errorMessage);
      }
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ khi tìm kiếm sản phẩm.');
    } on SocketException {
      throw Exception('Không thể kết nối đến máy chủ. Vui lòng kiểm tra kết nối mạng hoặc server.');
    } on http.ClientException catch (e) {
      throw Exception('Lỗi kết nối đến máy chủ (ClientException) khi tìm kiếm: ${e.message}');
    } catch (e) {
      print('ProductApiService: Lỗi không mong muốn khi tìm kiếm sản phẩm: $e');
      throw Exception('Đã xảy ra lỗi không mong muốn khi tìm kiếm: $e');
    }
  }
}