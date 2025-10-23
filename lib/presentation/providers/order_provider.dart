// File: lib/presentation/providers/order_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/order.dart';
import '../../data/models/create_order_request.dart';
import '../../data/repositories/order_repository.dart';

enum OrderCreateStatus { initial, loading, success, error }
enum OrderListStatus { initial, loading, loaded, error }
enum OrderDetailStatus { initial, loading, loaded, error }

class OrderProvider with ChangeNotifier {
  final OrderApiRepository _orderRepository;

  OrderProvider({required OrderApiRepository orderRepository})
      : _orderRepository = orderRepository;

  OrderCreateStatus _orderCreateStatus = OrderCreateStatus.initial;
  Order? _lastCreatedOrder;
  String? _orderCreateErrorMessage;

  OrderCreateStatus get orderCreateStatus => _orderCreateStatus;
  Order? get lastCreatedOrder => _lastCreatedOrder;
  String? get orderCreateErrorMessage => _orderCreateErrorMessage;

  OrderListStatus _orderListStatus = OrderListStatus.initial;
  List<Order> _userOrders = [];
  String? _orderListErrorMessage;

  OrderListStatus get orderListStatus => _orderListStatus;
  List<Order> get userOrders => _userOrders;
  String? get orderListErrorMessage => _orderListErrorMessage;

  OrderDetailStatus _orderDetailStatus = OrderDetailStatus.initial;
  Order? _selectedOrder;
  String? _orderDetailErrorMessage;

  OrderDetailStatus get orderDetailStatus => _orderDetailStatus;
  Order? get selectedOrder => _selectedOrder;
  String? get orderDetailErrorMessage => _orderDetailErrorMessage;

  Future<Order?> createOrder({
    required String token,
    required CreateOrderRequest request,
  }) async {
    _orderCreateStatus = OrderCreateStatus.loading;
    _orderCreateErrorMessage = null;
    _lastCreatedOrder = null;
    notifyListeners();
    try {
      final createdOrder = await _orderRepository.createOrder(token, request);
      _lastCreatedOrder = createdOrder;
      _orderCreateStatus = OrderCreateStatus.success;
      notifyListeners();
      return createdOrder;
    } catch (e) {
      _orderCreateErrorMessage = e.toString();
      _orderCreateStatus = OrderCreateStatus.error;
      notifyListeners();
      return null;
    }
  }

  void resetCreateOrderStatus() {
    _orderCreateStatus = OrderCreateStatus.initial;
    _orderCreateErrorMessage = null;
    _lastCreatedOrder = null;
  }

  // SỬA ĐỔI PHƯƠNG THỨC NÀY: đổi tên tham số thành username
  Future<void> fetchUserOrders(String token, String username) async { // ĐỔI userId thành username
    _orderListStatus = OrderListStatus.loading;
    _orderListErrorMessage = null;
    notifyListeners();
    try {
      _userOrders = await _orderRepository.getMyOrders(token, username); // TRUYỀN username
      _orderListStatus = OrderListStatus.loaded;
    } catch (e) {
      _orderListErrorMessage = e.toString();
      _orderListStatus = OrderListStatus.error;
      _userOrders = [];
    }
    notifyListeners();
  }

  Future<void> fetchOrderDetail(String token, int orderId) async {
    _orderDetailStatus = OrderDetailStatus.loading;
    _orderDetailErrorMessage = null;
    _selectedOrder = null;
    notifyListeners();
    try {
      _selectedOrder = await _orderRepository.getOrderDetail(token, orderId);
      _orderDetailStatus = OrderDetailStatus.loaded;
      notifyListeners();
    } catch (e) {
      _orderDetailErrorMessage = e.toString();
      _orderDetailStatus = OrderDetailStatus.error;
      notifyListeners();
    }
  }

  void clearSelectedOrder() {
    _selectedOrder = null;
    _orderDetailStatus = OrderDetailStatus.initial;
  }
}