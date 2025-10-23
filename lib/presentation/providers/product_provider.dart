// File: lib/presentation/providers/product_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

enum ProductListState { initial, loading, loaded, error }
enum ProductDetailState { initial, loading, loaded, error, notFound }

class ProductProvider with ChangeNotifier {
  final ProductRepository _productRepository;

  ProductProvider({ProductRepository? productRepository})
      : _productRepository = productRepository ?? ProductRepository();

  // --- State cho Danh sách Sản phẩm Chung ---
  ProductListState _productListState = ProductListState.initial;
  List<Product> _products = [];
  String? _productListErrorMessage;
  int _currentPage = 0;
  int _totalPages = 0;
  bool _isLastPage = true;
  final int _pageSize = 10;

  ProductListState get productListState => _productListState;
  List<Product> get products => _products;
  String? get productListErrorMessage => _productListErrorMessage;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get isLastPage => _isLastPage;

  // --- State cho Chi tiết Sản phẩm ---
  ProductDetailState _productDetailState = ProductDetailState.initial;
  Product? _selectedProduct;
  String? _productDetailErrorMessage;

  ProductDetailState get productDetailState => _productDetailState;
  Product? get selectedProduct => _selectedProduct;
  String? get productDetailErrorMessage => _productDetailErrorMessage;

  // --- State cho Danh sách Sản phẩm THEO DANH MỤC ---
  ProductListState _productsByCatState = ProductListState.initial;
  List<Product> _productsByCategory = [];
  String? _productsByCatErrorMessage;
  int _currentByCatPage = 0;
  int _totalByCatPages = 0;
  bool _isLastByCatPage = true;
  int? _currentFetchingCategoryId;

  ProductListState get productsByCatState => _productsByCatState;
  List<Product> get productsByCategory => _productsByCategory;
  String? get productsByCatErrorMessage => _productsByCatErrorMessage;
  int get currentByCatPage => _currentByCatPage;
  int get totalByCatPages => _totalByCatPages;
  bool get isLastByCatPage => _isLastByCatPage;
  int? get currentFetchingCategoryId => _currentFetchingCategoryId;

  // --- State cho KẾT QUẢ TÌM KIẾM SẢN PHẨM ---
  ProductListState _searchResultState = ProductListState.initial;
  List<Product> _searchResults = [];
  String? _searchErrorMessage;
  int _currentSearchPage = 0;
  int _totalSearchPages = 0;
  bool _isLastSearchPage = true;
  String? _currentSearchKeyword;
  double? _currentSearchMinPrice;
  double? _currentSearchMaxPrice;
  String? _currentSearchSort;

  ProductListState get searchResultState => _searchResultState;
  List<Product> get searchResults => _searchResults;
  String? get searchErrorMessage => _searchErrorMessage;
  int get currentSearchPage => _currentSearchPage;
  int get totalSearchPages => _totalSearchPages;
  bool get isLastSearchPage => _isLastSearchPage;

  Future<void> fetchAllProducts({
    int page = 0,
    String? token,
    bool loadMore = false,
    String? sortBy,
    String? sortDir,
  }) async {
    if (_productListState == ProductListState.loading && !loadMore) return;
    if (loadMore && _isLastPage) return;

    _productListState = ProductListState.loading;
    if (!loadMore) {
      _products = [];
      _currentPage = 0;
    }
    _productListErrorMessage = null;
    if (_products.isEmpty) notifyListeners();

    try {
      final apiResponse = await _productRepository.getAllProductsPaginated(
        page: page,
        size: _pageSize,
        sortBy: sortBy,
        sortDir: sortDir,
        token: token,
      );
      if (loadMore) {
        _products.addAll(apiResponse.products);
      } else {
        _products = apiResponse.products;
      }
      _currentPage = apiResponse.pageNumber;
      _totalPages = apiResponse.totalPages;
      _isLastPage = apiResponse.isLastPage;
      _productListState = ProductListState.loaded;
      print("ProductProvider: Đã tải SP (chung). Trang: $_currentPage/$_totalPages.");
    } catch (e) {
      print('Lỗi trong ProductProvider.fetchAllProducts: $e');
      _productListErrorMessage = 'Không thể tải danh sách sản phẩm.';
      _productListState = ProductListState.error;
    }
    notifyListeners();
  }

  Future<void> fetchProductById(int productId, {String? token}) async {
    _productDetailState = ProductDetailState.loading;
    _selectedProduct = null;
    _productDetailErrorMessage = null;
    notifyListeners();

    try {
      _selectedProduct = await _productRepository.getProductById(productId, token: token);
      _productDetailState = ProductDetailState.loaded;
    } catch (e) {
      print('Lỗi trong ProductProvider.fetchProductById (ID: $productId): $e');
      _productDetailErrorMessage = 'Không thể tải chi tiết sản phẩm.';
      if (e.toString().toLowerCase().contains("not found") || e.toString().contains("404")) {
        _productDetailState = ProductDetailState.notFound;
      } else {
        _productDetailState = ProductDetailState.error;
      }
    }
    notifyListeners();
  }

  Future<void> fetchProductsByCategoryId({
    required int categoryId,
    required String token,
    int page = 0,
    bool loadMore = false,
    String? sort,
  }) async {
    if (_productsByCatState == ProductListState.loading && _currentFetchingCategoryId == categoryId && !loadMore) return;
    if (loadMore && _isLastByCatPage && _currentFetchingCategoryId == categoryId) return;

    if (_currentFetchingCategoryId != categoryId || !loadMore) {
      clearProductsByCategory();
      _currentFetchingCategoryId = categoryId;
      _currentByCatPage = 0;
    }

    _productsByCatState = ProductListState.loading;
    _productsByCatErrorMessage = null;
    if (_productsByCategory.isEmpty) notifyListeners();

    try {
      final apiResponse = await _productRepository.getProductsByCategoryIdPaginated(
        categoryId: categoryId,
        token: token,
        page: page,
        size: _pageSize,
        sort: sort,
      );

      if (loadMore) {
        _productsByCategory.addAll(apiResponse.products);
      } else {
        _productsByCategory = apiResponse.products;
      }
      _currentByCatPage = apiResponse.pageNumber;
      _totalByCatPages = apiResponse.totalPages;
      _isLastByCatPage = apiResponse.isLastPage;
      _productsByCatState = ProductListState.loaded;
      print("ProductProvider: Đã tải SP cho category $categoryId. Trang: $_currentByCatPage/$_totalByCatPages.");
    } catch (e) {
      print('Lỗi trong ProductProvider.fetchProductsByCategoryId (CatID: $categoryId): $e');
      _productsByCatErrorMessage = 'Không thể tải sản phẩm theo danh mục.';
      _productsByCatState = ProductListState.error;
    }
    notifyListeners();
  }

  void clearProductsByCategory() {
    _productsByCategory = [];
    _productsByCatState = ProductListState.initial;
    _currentByCatPage = 0;
    _totalByCatPages = 0;
    _isLastByCatPage = true;
    _productsByCatErrorMessage = null;
    _currentFetchingCategoryId = null;
  }

  Future<void> executeSearchProducts({
    String? keyword,
    double? minPrice,
    double? maxPrice,
    String? sort,
    String? token,
    int page = 0,
    bool loadMore = false,
  }) async {
    if (_searchResultState == ProductListState.loading && !loadMore) return;
    if (loadMore && _isLastSearchPage) return;

    _searchResultState = ProductListState.loading;
    if (!loadMore) {
      _searchResults = [];
      _currentSearchPage = 0;
      _currentSearchKeyword = keyword;
      _currentSearchMinPrice = minPrice;
      _currentSearchMaxPrice = maxPrice;
      _currentSearchSort = sort;
    }
    _searchErrorMessage = null;
    if (_searchResults.isEmpty) notifyListeners();

    try {
      final apiResponse = await _productRepository.searchProductsPaginated(
        keyword: _currentSearchKeyword,
        minPrice: _currentSearchMinPrice,
        maxPrice: _currentSearchMaxPrice,
        sort: _currentSearchSort,
        token: token,
        page: page,
        size: _pageSize,
      );

      if (loadMore) {
        _searchResults.addAll(apiResponse.products);
      } else {
        _searchResults = apiResponse.products;
      }
      _currentSearchPage = apiResponse.pageNumber;
      _totalSearchPages = apiResponse.totalPages;
      _isLastSearchPage = apiResponse.isLastPage;
      _searchResultState = ProductListState.loaded;
      print("ProductProvider: Tìm kiếm được ${apiResponse.products.length} SP. Trang: $_currentSearchPage/$_totalSearchPages.");
    } catch (e) {
      print('Lỗi trong ProductProvider.executeSearchProducts: $e');
      _searchErrorMessage = 'Không thể tìm kiếm sản phẩm.';
      _searchResultState = ProductListState.error;
    }
    notifyListeners();
  }

  void clearSearchResults() {
    _searchResults = [];
    _searchResultState = ProductListState.initial;
    _currentSearchPage = 0;
    _totalSearchPages = 0;
    _isLastSearchPage = true;
    _searchErrorMessage = null;
    _currentSearchKeyword = null;
    _currentSearchMinPrice = null;
    _currentSearchMaxPrice = null;
    _currentSearchSort = null;
    notifyListeners();
  }

  void clearSelectedProduct() {
    _selectedProduct = null;
    _productDetailState = ProductDetailState.initial;
  }
}