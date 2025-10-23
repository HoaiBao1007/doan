// File: lib/presentation/screens/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../data/models/product.dart';
import '../providers/product_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/chat_provider.dart';
import '../../config/env.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isInitialized = false;
  String? _sellerId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final productProvider = context.read<ProductProvider>();
          final authProvider = context.read<AuthProvider>();
          final token = authProvider.authToken;

          print("ProductDetailScreen: Fetching product with ID: ${widget.productId}, Token for API: $token");
          if (token != null) {
            productProvider.fetchProductById(widget.productId, token: token);
          } else {
            print("ProductDetailScreen: Auth token is null. Cannot fetch product details.");
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Phiên đăng nhập hết hạn hoặc không hợp lệ. Không thể tải chi tiết.'), backgroundColor: Colors.red),
              );
            }
          }
        }
      });
      _isInitialized = true;
    }
  }

  Future<void> _refreshProductDetail(BuildContext context) async {
    final productProvider = context.read<ProductProvider>();
    final authProvider = context.read<AuthProvider>();
    final token = authProvider.authToken;

    if (token != null) {
      await productProvider.fetchProductById(widget.productId, token: token);
      final product = productProvider.selectedProduct;
      if (product != null && product.sellerId != null) {
        setState(() {
          _sellerId = product.sellerId;
        });
      }
    } else {
      print("ProductDetailScreen: Auth token is null. Cannot refresh product details.");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể làm mới: Phiên đăng nhập không hợp lệ.'), backgroundColor: Colors.orange),
        );
      }
    }
  }

  Future<void> _handleAddToCart(BuildContext context, Product product) async {
    final authProvider = context.read<AuthProvider>();
    final cartProvider = context.read<CartProvider>();

    if (!authProvider.isAuthenticated || authProvider.authToken == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng.'), backgroundColor: Colors.orange),
        );
      }
      return;
    }

    if (!cartProvider.isCartInitialized) {
      print("ProductDetailScreen: Cart ID chưa có hoặc chưa initialized, đang thử đảm bảo khởi tạo...");
      final cartId = await cartProvider.ensureCartInitialized(authProvider.authToken!);
      if (cartId == null || cartId.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(cartProvider.cartErrorMessage ?? 'Không thể khởi tạo giỏ hàng. Vui lòng thử lại.'), backgroundColor: Colors.red),
          );
        }
        return;
      }
    }

    final success = await cartProvider.addItemToCart(
      authProvider.authToken!,
      product.id.toString(),
      1,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã thêm ${product.name} vào giỏ!'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(cartProvider.addItemErrorMessage ?? 'Thêm vào giỏ thất bại.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _handleMessageSeller(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    if (!authProvider.isAuthenticated || authProvider.authToken == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng đăng nhập để nhắn tin với người bán.'), backgroundColor: Colors.orange),
        );
      }
      return;
    }

    final buyerId = authProvider.userId;
    if (_sellerId == null || buyerId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Không tìm thấy thông tin người bán hoặc người mua. Vui lòng thử lại.'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Thử lại',
              textColor: Colors.white,
              onPressed: () => _refreshProductDetail(context),
            ),
          ),
        );
      }
      return;
    }

    final conversation = await chatProvider.createOrGetConversationWithSeller(_sellerId!, buyerId: buyerId);
    if (conversation != null) {
      chatProvider.setActiveConversation(conversation.id);
      Navigator.pushNamed(context, '/chat');
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tạo cuộc trò chuyện. Vui lòng thử lại.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final cartAddItemStatus = context.watch<CartProvider>().addItemStatus;

    return Scaffold(
      appBar: AppBar(
        title: Consumer<ProductProvider>(
          builder: (ctx, provider, _) {
            if (provider.productDetailState == ProductDetailState.loaded && provider.selectedProduct != null) {
              return Text(provider.selectedProduct!.name, overflow: TextOverflow.ellipsis);
            }
            return const Text('Chi Tiết Sản Phẩm');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _refreshProductDetail(context),
            tooltip: 'Tải lại chi tiết',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (ctx, productProvider, child) {
                final productState = productProvider.productDetailState;
                final product = productProvider.selectedProduct;

                if (productState == ProductDetailState.loading && product == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (productState == ProductDetailState.error || productState == ProductDetailState.notFound) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 48),
                          const SizedBox(height: 16),
                          const Text(
                            'Không thể tải chi tiết sản phẩm. Vui lòng thử lại sau.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: const Text('Thử lại'),
                            onPressed: () => _refreshProductDetail(context),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (product == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_sellerId == null && product.sellerId != null) {
                  setState(() {
                    _sellerId = product.sellerId;
                  });
                } else if (_sellerId == null) {
                  print("ProductDetailScreen: sellerId is null for product ID ${widget.productId}");
                }

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        width: double.infinity,
                        child: _buildProductImage(product),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currencyFormatter.format(product.price),
                              style: const TextStyle(fontSize: 20, color: Colors.red, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  product.stockQuantity > 0 && product.isActive
                                      ? Icons.check_circle_outline
                                      : Icons.remove_circle_outline,
                                  color: product.stockQuantity > 0 && product.isActive
                                      ? Colors.green.shade700
                                      : Colors.red.shade700,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  product.stockQuantity > 0 && product.isActive
                                      ? 'Còn hàng (Số lượng: ${product.stockQuantity})'
                                      : (product.isActive ? 'Hết hàng' : 'Ngừng bán'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: product.stockQuantity > 0 && product.isActive
                                        ? Colors.green.shade700
                                        : Colors.red.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            if (product.description != null && product.description!.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const Text(
                                'Mô tả sản phẩm:',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                product.description!,
                                style: const TextStyle(fontSize: 14, height: 1.5),
                              ),
                              const SizedBox(height: 16),
                              const Divider(),
                            ],
                            if (product.sku != null && product.sku!.isNotEmpty)
                              _buildDetailRow(context, 'SKU:', product.sku!),
                            if (product.categoryId != null)
                              _buildDetailRow(context, 'Mã danh mục:', product.categoryId.toString()),
                            if (product.categoryName != null && product.categoryName!.isNotEmpty)
                              _buildDetailRow(context, 'Tên danh mục:', product.categoryName!),
                            if (product.createdAt != null)
                              _buildDetailRow(context, 'Ngày tạo:',
                                  DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(product.createdAt!))),
                            if (product.updatedAt != null)
                              _buildDetailRow(context, 'Cập nhật lúc:',
                                  DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(product.updatedAt!))),
                            if (_sellerId != null) _buildDetailRow(context, 'Người bán:', 'ID: $_sellerId'),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8.0),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleMessageSeller(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text(
                      'Nhắn tin',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Consumer<ProductProvider>(
                    builder: (ctx, productProvider, child) {
                      final product = productProvider.selectedProduct;
                      if (product == null) {
                        return const SizedBox.shrink();
                      }
                      return ElevatedButton(
                        onPressed: (product.isActive && product.stockQuantity > 0 && cartAddItemStatus != CartOperationStatus.loading)
                            ? () => _handleAddToCart(context, product)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(
                          cartAddItemStatus == CartOperationStatus.loading ? 'Đang thêm...' : 'Thêm vào giỏ hàng',
                          style: const TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label ',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'Chưa có thông tin',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(Product product) {
    if (product.imageUrl == null || product.imageUrl!.isEmpty) {
      return Container(
        color: Colors.grey[200],
        child: Center(child: Icon(Icons.image_not_supported_outlined, size: 60, color: Colors.grey[400])),
      );
    }

    return CachedNetworkImage(
      imageUrl: product.imageUrl!,
      placeholder: (context, url) => Container(
        color: Colors.grey[200],
        child: const Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[200],
        child: Center(child: Icon(Icons.broken_image_outlined, size: 60, color: Colors.grey[400])),
      ),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }
}