// File: lib/data/repositories/product_repository.dart
import '../models/product.dart';
import '../datasources/remote/product_api_service.dart';

class ProductRepository {
  final ProductApiService _apiService;

  ProductRepository({ProductApiService? apiService})
      : _apiService = apiService ?? ProductApiService();

  Future<ProductListApiResponse> getAllProductsPaginated({
    int page = 0,
    int size = 10,
    String? sortBy,
    String? sortDir,
    String? token,
  }) async {
    try {
      String? sortParam;
      if (sortBy != null && sortDir != null) {
        sortParam = '$sortBy,$sortDir';
      } else if (sortBy != null) {
        sortParam = sortBy;
      }
      return await _apiService.getAllProductsApiResponse(
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
        token: token,
      );
    } catch (e) {
      print('Lỗi trong ProductRepository.getAllProductsPaginated: $e');
      throw Exception('Không thể tải danh sách sản phẩm: $e');
    }
  }

  Future<Product> getProductById(int productId, {String? token}) async {
    try {
      return await _apiService.getProductById(productId, token: token);
    } catch (e) {
      print('Lỗi trong ProductRepository.getProductById (ID: $productId): $e');
      throw Exception('Không thể lấy thông tin sản phẩm (ID: $productId): $e');
    }
  }

  Future<ProductListApiResponse> getProductsByCategoryIdPaginated({
    required int categoryId,
    int page = 0,
    int size = 10,
    String? sort,
    String? token,
  }) async {
    try {
      return await _apiService.getProductsByCategoryIdApiResponse(
        categoryId: categoryId,
        page: page,
        size: size,
        sort: sort,
        token: token,
      );
    } catch (e) {
      print('Lỗi trong ProductRepository.getProductsByCategoryIdPaginated (CatID: $categoryId): $e');
      throw Exception('Không thể tải sản phẩm theo danh mục (CatID: $categoryId): $e');
    }
  }

  Future<ProductListApiResponse> searchProductsPaginated({
    String? keyword,
    double? minPrice,
    double? maxPrice,
    int page = 0,
    int size = 10,
    String? sort,
    String? token,
  }) async {
    try {
      return await _apiService.searchProducts(
        keyword: keyword,
        minPrice: minPrice,
        maxPrice: maxPrice,
        page: page,
        size: size,
        sort: sort,
        token: token,
      );
    } catch (e) {
      print('Lỗi trong ProductRepository.searchProductsPaginated: $e');
      throw Exception('Không thể tìm kiếm sản phẩm: $e');
    }
  }
}