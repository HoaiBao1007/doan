import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/cart.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final Map<String, bool> _isUpdatingItemQuantity = {};
  final Map<String, bool> _isDeletingItem = {};

  Future<void> _removeItem(BuildContext scaffoldContext, String productIdOfItemToRemove) async {
    final authProvider = context.read<AuthProvider>();
    final cartProvider = context.read<CartProvider>();
    final token = authProvider.authToken;

    if (token == null) {
      ScaffoldMessenger.of(scaffoldContext).showSnackBar(
        const SnackBar(content: Text('Phiên đăng nhập không hợp lệ.'), backgroundColor: Colors.red),
      );
      return;
    }
    final itemInCart = cartProvider.currentCart?.items.firstWhere(
          (it) => it.productId == productIdOfItemToRemove,
      orElse: () => CartItem(productId: '', quantity: 0),
    );
    if (itemInCart == null || itemInCart.productId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(scaffoldContext).showSnackBar(
          const SnackBar(content: Text('Sản phẩm này không còn trong giỏ. Đang làm mới...'), backgroundColor: Colors.orange),
        );
        await cartProvider.fetchMyCart(token);
      }
      return;
    }
    setState(() => _isDeletingItem[productIdOfItemToRemove] = true);
    final success = await cartProvider.removeItemFromCart(token, productIdOfItemToRemove);
    if (mounted) {
      setState(() => _isDeletingItem.remove(productIdOfItemToRemove));
      if (success) {
        // Làm mới giỏ hàng sau khi xóa thành công
        await cartProvider.fetchMyCart(token);
        // Debug dữ liệu sau khi làm mới
        print('Cart items after removal: ${cartProvider.currentCart?.items.map((item) => 'Product ID: ${item.productId}, Name: ${item.productName}')}');
        ScaffoldMessenger.of(scaffoldContext).showSnackBar(
          const SnackBar(content: Text('Đã xóa sản phẩm khỏi giỏ hàng.'), backgroundColor: Colors.green),
        );
      } else {
        String errorMessage = cartProvider.removeItemErrorMessage ?? 'Xóa sản phẩm thất bại.';
        if (cartProvider.removeItemErrorMessage != null &&
            (cartProvider.removeItemErrorMessage!.toLowerCase().contains("not in cart") ||
                cartProvider.removeItemErrorMessage!.toLowerCase().contains("product $productIdOfItemToRemove not in cart".toLowerCase()))) {
          errorMessage = 'Sản phẩm này không còn trong giỏ. Giỏ hàng sẽ được làm mới.';
          await cartProvider.fetchMyCart(token);
        }
        ScaffoldMessenger.of(scaffoldContext).showSnackBar(SnackBar(content: Text(errorMessage), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _clearEntireCart(BuildContext scaffoldContext) async {
    final authProvider = context.read<AuthProvider>();
    final cartProvider = context.read<CartProvider>();
    final token = authProvider.authToken;
    if (token == null) {
      ScaffoldMessenger.of(scaffoldContext).showSnackBar(const SnackBar(content: Text('Phiên đăng nhập không hợp lệ.'), backgroundColor: Colors.red));
      return;
    }
    final confirmClear = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Xác nhận xóa tất cả'),
        content: const Text('Bạn có chắc muốn xóa toàn bộ sản phẩm khỏi giỏ hàng không?'),
        actions: <Widget>[
          TextButton(child: const Text('Hủy'), onPressed: () => Navigator.of(dialogContext).pop(false)),
          TextButton(
            child: const Text('Xóa tất cả', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmClear == true) {
      final success = await cartProvider.clearMyCart(token, calledAfterOrderCreation: false);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(scaffoldContext).showSnackBar(const SnackBar(content: Text('Đã xóa toàn bộ sản phẩm khỏi giỏ hàng.'), backgroundColor: Colors.green));
        } else {
          ScaffoldMessenger.of(scaffoldContext).showSnackBar(SnackBar(content: Text(cartProvider.clearCartErrorMessage ?? 'Xóa toàn bộ giỏ hàng thất bại.'), backgroundColor: Colors.red));
        }
      }
    }
  }

  Future<void> _updateQuantity(BuildContext scaffoldContext, String productIdToUpdate, int newQuantity) async {
    final authProvider = context.read<AuthProvider>();
    final cartProvider = context.read<CartProvider>();
    final token = authProvider.authToken;

    if (token == null) {
      ScaffoldMessenger.of(scaffoldContext).showSnackBar(
        const SnackBar(content: Text('Phiên đăng nhập không hợp lệ.'), backgroundColor: Colors.red),
      );
      return;
    }
    final itemInCart = cartProvider.currentCart?.items.firstWhere(
          (it) => it.productId == productIdToUpdate,
      orElse: () => CartItem(productId: '', quantity: 0),
    );
    if (itemInCart == null || itemInCart.productId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(scaffoldContext).showSnackBar(
          const SnackBar(content: Text('Sản phẩm này không còn trong giỏ để cập nhật. Đang làm mới...'), backgroundColor: Colors.orange),
        );
        await cartProvider.fetchMyCart(token);
      }
      return;
    }
    setState(() => _isUpdatingItemQuantity[productIdToUpdate] = true);
    final success = await cartProvider.updateItemQuantity(token, productIdToUpdate, newQuantity);
    if (mounted) {
      setState(() => _isUpdatingItemQuantity.remove(productIdToUpdate));
      if (!success) {
        String errorMessage = cartProvider.updateQuantityErrorMessage ?? 'Cập nhật số lượng thất bại.';
        if (cartProvider.updateQuantityErrorMessage != null &&
            (cartProvider.updateQuantityErrorMessage!.toLowerCase().contains("not in cart") ||
                cartProvider.updateQuantityErrorMessage!.toLowerCase().contains("product $productIdToUpdate not in cart".toLowerCase()))) {
          errorMessage = 'Sản phẩm này không còn trong giỏ hoặc đã bị xóa. Giỏ hàng sẽ được làm mới.';
          await cartProvider.fetchMyCart(token);
        }
        ScaffoldMessenger.of(scaffoldContext).showSnackBar(SnackBar(content: Text(errorMessage), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final authProvider = context.watch<AuthProvider>();
    final cart = cartProvider.currentCart;
    final isLoadingCart = cartProvider.fetchCartStatus == CartFetchStatus.loading || cartProvider.cartInitStatus == CartInitStatus.initializing;
    final isClearingCart = cartProvider.clearCartStatus == CartOperationStatus.loading;
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ Hàng Của Bạn'),
        actions: [
          if (cart != null && cart.items.isNotEmpty && !isClearingCart)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Xóa toàn bộ giỏ hàng',
              onPressed: () => _clearEntireCart(context),
            ),
          if (isClearingCart)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0)),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới giỏ hàng',
            onPressed: isClearingCart ? null : () {
              final token = authProvider.authToken;
              if (authProvider.isAuthenticated && token != null) {
                cartProvider.fetchMyCart(token);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vui lòng đăng nhập để làm mới giỏ hàng.'), backgroundColor: Colors.orange),
                );
              }
            },
          ),
        ],
      ),
      body: Builder(
        builder: (BuildContext scaffoldContext) {
          if (!authProvider.isAuthenticated) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.login, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Vui lòng đăng nhập để xem giỏ hàng.'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Chức năng đăng nhập chưa được kết nối.')),
                      );
                    },
                    child: const Text('Đăng nhập'),
                  ),
                ],
              ),
            );
          }
          if (isLoadingCart && cart == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (cartProvider.fetchCartStatus == CartFetchStatus.error && cart == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(cartProvider.fetchCartErrorMessage ?? 'Không thể tải giỏ hàng. Vui lòng thử lại.'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      final token = authProvider.authToken;
                      if (token != null) {
                        cartProvider.fetchMyCart(token);
                      }
                    },
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }
          if (cart == null || cart.items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Giỏ hàng của bạn đang trống.'),
                ],
              ),
            );
          }

          final double totalSum = cart.grandTotal != null && cart.grandTotal! >= 0
              ? cart.grandTotal!
              : cart.items.fold<double>(0.0, (double previousSum, CartItem currentItem) {
            final double itemPriceForCalc = currentItem.currentPrice ?? currentItem.priceAtAddition ?? 0.0;
            if (itemPriceForCalc == 0.0) {
              print('Warning: Giá của sản phẩm ${currentItem.productId} là 0.0, có thể dữ liệu không hợp lệ.');
            }
            final double itemTotal = currentItem.lineItemTotal ?? (itemPriceForCalc * currentItem.quantity);
            return previousSum + itemTotal;
          });

          return Column(
            children: [
              if ((cartProvider.removeItemStatus == CartOperationStatus.loading && _isDeletingItem.isEmpty && !isClearingCart) ||
                  (cartProvider.updateQuantityStatus == CartOperationStatus.loading && _isUpdatingItemQuantity.isEmpty && !isClearingCart))
                const Padding(padding: EdgeInsets.all(8.0), child: Center(child: LinearProgressIndicator())),
              Expanded(
                child: ListView.builder(
                  itemCount: cart.items.length,
                  itemBuilder: (ctx, index) {
                    final item = cart.items[index];
                    final double itemPrice = item.currentPrice ?? item.priceAtAddition ?? 0.0;
                    if (itemPrice == 0.0) {
                      print('Warning: Giá của sản phẩm ${item.productId} là 0.0, có thể dữ liệu không hợp lệ.');
                    }
                    final double itemLineTotal = item.lineItemTotal != null && item.lineItemTotal! >= 0
                        ? item.lineItemTotal!
                        : (itemPrice * item.quantity);
                    final String itemProductId = item.productId;
                    final bool isCurrentlyDeleting = _isDeletingItem[itemProductId] ?? false;
                    final bool isCurrentlyUpdatingQty = _isUpdatingItemQuantity[itemProductId] ?? false;

                    if (itemProductId.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    // Debug dữ liệu của item
                    print('Rendering item: Product ID: ${item.productId}, Name: ${item.productName}');

                    return Opacity(
                      opacity: (isCurrentlyDeleting || isCurrentlyUpdatingQty) ? 0.5 : 1.0,
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: ListTile(
                          leading: SizedBox(
                            width: 60,
                            height: 60,
                            child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                ? CachedNetworkImage(
                              imageUrl: item.imageUrl!,
                              fit: BoxFit.cover,
                              placeholder: (c, u) => const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.0))),
                              errorWidget: (c, u, e) => const Icon(Icons.broken_image, size: 40),
                            )
                                : const Icon(Icons.image_not_supported, size: 40),
                          ),
                          title: Text(
                            item.productName ?? 'Sản phẩm không tên (ID: ${item.productId})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('SL: '),
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline, size: 20),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: (isCurrentlyDeleting || isCurrentlyUpdatingQty || item.quantity <= 1) ? null : () {
                                      _updateQuantity(scaffoldContext, item.productId, item.quantity - 1);
                                    },
                                  ),
                                  isCurrentlyUpdatingQty
                                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.5))
                                      : Text('${item.quantity}', style: const TextStyle(fontSize: 16)),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline, size: 20),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: (isCurrentlyDeleting || isCurrentlyUpdatingQty) ? null : () {
                                      _updateQuantity(scaffoldContext, item.productId, item.quantity + 1);
                                    },
                                  ),
                                ],
                              ),
                              Text('Đơn giá: ${currencyFormatter.format(itemPrice)}'),
                              if (item.quantity > 0)
                                Text('Tổng: ${currencyFormatter.format(itemLineTotal)}', style: const TextStyle(fontWeight: FontWeight.w500)),
                            ],
                          ),
                          trailing: isCurrentlyDeleting
                              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.0))
                              : IconButton(
                            icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                            tooltip: 'Xóa sản phẩm',
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext dialogContext) => AlertDialog(
                                  title: const Text('Xác nhận xóa'),
                                  content: Text('Bạn có chắc muốn xóa "${item.productName ?? 'sản phẩm này (ID: ${item.productId})'}"?'),
                                  actions: <Widget>[
                                    TextButton(child: const Text('Hủy'), onPressed: () => Navigator.of(dialogContext).pop()),
                                    TextButton(
                                      child: const Text('Xóa', style: TextStyle(color: Colors.red)),
                                      onPressed: () {
                                        Navigator.of(dialogContext).pop();
                                        _removeItem(scaffoldContext, item.productId);
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          isThreeLine: true,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 0,
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tổng cộng:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        Text(
                          currencyFormatter.format(totalSum),
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.payment_outlined),
                        label: const Text('Tiến hành Thanh Toán'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        onPressed: (cart.items.isEmpty || isClearingCart || cartProvider.removeItemStatus == CartOperationStatus.loading || cartProvider.updateQuantityStatus == CartOperationStatus.loading)
                            ? null
                            : () {
                          Navigator.of(scaffoldContext).push(
                            MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}