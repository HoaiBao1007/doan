// File: lib/presentation/providers/cart_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/datasources/local/auth_local_datasource.dart';
import '../../data/models/cart.dart';

enum CartInitStatus { unknown, initializing, initialized, error }
enum CartOperationStatus { initial, loading, success, error }
enum CartFetchStatus { initial, loading, success, error }

class CartProvider with ChangeNotifier {
  final CartRepository _cartRepository;
  final AuthLocalDataSource _authLocalDataSource;

  CartProvider({
    required CartRepository cartRepository, // Yêu cầu CartRepository
    required AuthLocalDataSource authLocalDataSource,
  })  : _cartRepository = cartRepository,
        _authLocalDataSource = authLocalDataSource;

  CartInitStatus _cartInitStatus = CartInitStatus.unknown;
  String? _cartId;
  Cart? _currentCart;
  String? _cartErrorMessage;

  CartOperationStatus _addItemStatus = CartOperationStatus.initial;
  String? _addItemErrorMessage;

  CartOperationStatus _removeItemStatus = CartOperationStatus.initial;
  String? _removeItemErrorMessage;

  CartOperationStatus _clearCartStatus = CartOperationStatus.initial;
  String? _clearCartErrorMessage;

  CartOperationStatus _updateQuantityStatus = CartOperationStatus.initial;
  String? _updateQuantityErrorMessage;

  CartFetchStatus _fetchCartStatus = CartFetchStatus.initial;
  String? _fetchCartErrorMessage;

  // Getters
  CartInitStatus get cartInitStatus => _cartInitStatus;
  String? get cartId => _cartId;
  Cart? get currentCart => _currentCart;
  String? get cartErrorMessage => _cartErrorMessage;
  bool get isCartInitialized => _cartId != null && _cartId!.isNotEmpty && _cartInitStatus == CartInitStatus.initialized;

  CartOperationStatus get addItemStatus => _addItemStatus;
  String? get addItemErrorMessage => _addItemErrorMessage;

  CartOperationStatus get removeItemStatus => _removeItemStatus;
  String? get removeItemErrorMessage => _removeItemErrorMessage;

  CartOperationStatus get clearCartStatus => _clearCartStatus;
  String? get clearCartErrorMessage => _clearCartErrorMessage;

  CartOperationStatus get updateQuantityStatus => _updateQuantityStatus;
  String? get updateQuantityErrorMessage => _updateQuantityErrorMessage;

  CartFetchStatus get fetchCartStatus => _fetchCartStatus;
  String? get fetchCartErrorMessage => _fetchCartErrorMessage;


  Future<void> loadSavedCartId({String? currentToken}) async {
    _cartId = await _authLocalDataSource.getCartId();
    if (_cartId != null && _cartId!.isNotEmpty) {
      _cartInitStatus = CartInitStatus.initialized;
      if (currentToken != null && currentToken.isNotEmpty) {
        await fetchMyCart(currentToken);
      } else {
        notifyListeners();
      }
    } else {
      _cartInitStatus = CartInitStatus.unknown;
      _currentCart = null;
      notifyListeners();
    }
  }

  Future<String?> ensureCartInitialized(String token) async {
    if (isCartInitialized && _currentCart != null) { // Chỉ fetch lại nếu _currentCart là null
      return _cartId;
    }
    if (isCartInitialized && _currentCart == null) {
      await fetchMyCart(token);
      return _cartId;
    }

    _cartInitStatus = CartInitStatus.initializing;
    _cartErrorMessage = null;
    notifyListeners();
    try {
      final fetchedCartId = await _cartRepository.initializeCart(token);
      _cartId = fetchedCartId;
      await _authLocalDataSource.saveCartId(_cartId!);
      _cartInitStatus = CartInitStatus.initialized;
      await fetchMyCart(token); // Fetch cart sau khi init
      return _cartId;
    } catch (e) {
      _cartErrorMessage = e.toString();
      _cartInitStatus = CartInitStatus.error;
      _cartId = null;
      _currentCart = null;
      notifyListeners();
      return null;
    }
  }

  Future<bool> addItemToCart(String token, String productId, int quantity) async {
    if (!isCartInitialized) {
      String? ensuredCartId = await ensureCartInitialized(token);
      if (ensuredCartId == null || ensuredCartId.isEmpty) {
        _addItemErrorMessage = _cartErrorMessage ?? "Lỗi: Giỏ hàng chưa sẵn sàng.";
        _addItemStatus = CartOperationStatus.error;
        notifyListeners();
        return false;
      }
    }
    _addItemStatus = CartOperationStatus.loading;
    _addItemErrorMessage = null;
    notifyListeners();
    try {
      final request = AddToCartRequest(productId: productId, quantity: quantity);
      final updatedCart = await _cartRepository.addItemToCart(token, request);
      _currentCart = updatedCart;
      _cartId = updatedCart.id;
      _addItemStatus = CartOperationStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _addItemErrorMessage = e.toString();
      _addItemStatus = CartOperationStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchMyCart(String token) async {
    // if (_cartId == null || _cartId!.isEmpty) { // Bỏ qua kiểm tra này nếu ensureCartInitialized đã gọi
    //   _fetchCartStatus = CartFetchStatus.error;
    //   _fetchCartErrorMessage = "Giỏ hàng chưa được khởi tạo để lấy chi tiết.";
    //   _currentCart = null;
    //   notifyListeners();
    //   return;
    // }
    _fetchCartStatus = CartFetchStatus.loading;
    _fetchCartErrorMessage = null;
    notifyListeners(); // Notify trước khi gọi API
    try {
      final cartData = await _cartRepository.getMyCart(token);
      _currentCart = cartData;
      _cartId = cartData.id; // Cập nhật cartId từ response
      _fetchCartStatus = CartFetchStatus.success;
      _cartInitStatus = CartInitStatus.initialized; // Đảm bảo trạng thái init đúng
      notifyListeners();
    } catch (e) {
      _fetchCartErrorMessage = e.toString();
      _fetchCartStatus = CartFetchStatus.error;
      // Không nên đặt _currentCart = null ở đây nếu fetch thất bại,
      // giữ lại dữ liệu cũ (nếu có) để người dùng vẫn thấy.
      notifyListeners();
    }
  }

  Future<bool> removeItemFromCart(String token, String productId) async {
    if (!isCartInitialized || _cartId == null) {
      _removeItemErrorMessage = "Giỏ hàng không hợp lệ để xóa sản phẩm.";
      _removeItemStatus = CartOperationStatus.error;
      notifyListeners();
      return false;
    }
    _removeItemStatus = CartOperationStatus.loading;
    _removeItemErrorMessage = null;
    notifyListeners();
    try {
      final updatedCart = await _cartRepository.removeItemFromCart(token, productId);
      _currentCart = updatedCart;
      _cartId = updatedCart.id;
      _removeItemStatus = CartOperationStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _removeItemErrorMessage = e.toString();
      _removeItemStatus = CartOperationStatus.error;
      notifyListeners();
      return false;
    }
  }

  // CẬP NHẬT HÀM NÀY
  Future<bool> clearMyCart(String token, {bool calledAfterOrderCreation = false}) async {
    if (!isCartInitialized && !calledAfterOrderCreation) { // Nếu không phải sau khi tạo đơn hàng và giỏ chưa init
      _clearCartErrorMessage = "Giỏ hàng chưa được khởi tạo để xóa.";
      _clearCartStatus = CartOperationStatus.error;
      notifyListeners();
      return false;
    }

    // Nếu được gọi sau khi tạo đơn hàng thành công, chỉ cần xóa trạng thái client
    if (calledAfterOrderCreation) {
      print("CartProvider: Xóa trạng thái giỏ hàng ở client sau khi tạo đơn hàng.");
      _currentCart = Cart(id: _cartId ?? 'unknown_after_order', userId: _currentCart?.userId ?? '', items: []);
      // _cartId có thể vẫn giữ nguyên hoặc xóa tùy logic của bạn sau khi đặt hàng
      // Nếu API tạo đơn hàng đã làm trống giỏ trên server, cartId này có thể không còn hợp lệ.
      // Có thể cần gọi ensureCartInitialized lại nếu người dùng tiếp tục mua sắm.
      _clearCartStatus = CartOperationStatus.success;
      notifyListeners();
      return true;
    }

    // Nếu người dùng chủ động xóa toàn bộ giỏ hàng (không phải sau khi đặt hàng)
    print("CartProvider: Đang xóa toàn bộ sản phẩm trong giỏ hàng ID: $_cartId thông qua API.");
    _clearCartStatus = CartOperationStatus.loading;
    _clearCartErrorMessage = null;
    notifyListeners();

    try {
      await _cartRepository.clearMyCart(token); // Gọi API xóa giỏ hàng trên server
      // Sau khi API thành công, cập nhật client state
      _currentCart = Cart(id: _cartId!, userId: _currentCart?.userId ?? '', items: []);
      _clearCartStatus = CartOperationStatus.success;
      print("CartProvider: Xóa toàn bộ giỏ hàng trên server và client thành công.");
      notifyListeners();
      return true;
    } catch (e) {
      print('CartProvider: Lỗi khi gọi API xóa toàn bộ giỏ hàng - $e');
      _clearCartErrorMessage = e.toString();
      _clearCartStatus = CartOperationStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> clearCartOnLogout() async {
    _cartId = null;
    _currentCart = null;
    _cartInitStatus = CartInitStatus.unknown;
    _addItemStatus = CartOperationStatus.initial;
    _removeItemStatus = CartOperationStatus.initial;
    _clearCartStatus = CartOperationStatus.initial;
    _updateQuantityStatus = CartOperationStatus.initial;
    _fetchCartStatus = CartFetchStatus.initial;
    _cartErrorMessage = null;
    _addItemErrorMessage = null;
    _removeItemErrorMessage = null;
    _clearCartErrorMessage = null;
    _updateQuantityErrorMessage = null;
    _fetchCartErrorMessage = null;
    await _authLocalDataSource.clearCartId();
    notifyListeners();
    return;
  }

  Future<bool> updateItemQuantity(String token, String productId, int newQuantity) async {
    if (newQuantity <= 0) {
      return await removeItemFromCart(token, productId);
    }
    if (!isCartInitialized || _cartId == null) {
      _updateQuantityErrorMessage = "Giỏ hàng không hợp lệ để cập nhật số lượng.";
      _updateQuantityStatus = CartOperationStatus.error;
      notifyListeners();
      return false;
    }
    _updateQuantityStatus = CartOperationStatus.loading;
    _updateQuantityErrorMessage = null;
    notifyListeners();
    try {
      final updatedCart = await _cartRepository.updateCartItemQuantity(token, productId, newQuantity);
      _currentCart = updatedCart;
      _cartId = updatedCart.id;
      _updateQuantityStatus = CartOperationStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _updateQuantityErrorMessage = e.toString();
      _updateQuantityStatus = CartOperationStatus.error;
      notifyListeners();
      return false;
    }
  }
}
