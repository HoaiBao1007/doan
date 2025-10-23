// File: lib/data/repositories/cart_repository.dart
import '../datasources/remote/cart_api_service.dart';
import '../models/cart.dart';

class CartRepository {
  final CartApiService _cartApiService;

  CartRepository({CartApiService? cartApiService})
      : _cartApiService = cartApiService ?? CartApiService();

  Future<String> initializeCart(String token) async {
    return await _cartApiService.initCartForCurrentUser(token);
  }

  Future<Cart> addItemToCart(String token, AddToCartRequest request) async {
    return await _cartApiService.addItemToCart(token, request);
  }

  Future<Cart> getMyCart(String token) async {
    return await _cartApiService.getMyCart(token);
  }

  // SỬA Ở ĐÂY: Dùng productId
  Future<Cart> removeItemFromCart(String token, String productId) async {
    return await _cartApiService.removeItemFromCart(token, productId);
  }

  Future<void> clearMyCart(String token) async {
    return await _cartApiService.clearMyCart(token);
  }

  // SỬA Ở ĐÂY: Dùng productId
  Future<Cart> updateCartItemQuantity(String token, String productId, int newQuantity) async {
    return await _cartApiService.updateCartItemQuantity(token, productId, newQuantity);
  }
}
