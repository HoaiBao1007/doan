import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final authProvider = context.read<AuthProvider>();
          final cartProvider = context.read<CartProvider>();

          if (authProvider.isAuthenticated) {
            final token = authProvider.authToken;
            if (token != null) {
              context.read<ProductProvider>().fetchAllProducts(token: token);
              cartProvider.ensureCartInitialized(token);
            } else {
              print("ProductListScreen: Auth token is null despite being authenticated.");
              cartProvider.clearCartOnLogout();
            }
          } else {
            cartProvider.clearCartOnLogout();
          }
        }
      });
      _isInitialized = true;
    }
  }

  Future<void> _refreshProducts(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isAuthenticated) {
      final token = authProvider.authToken;
      if (token != null) {
        await context.read<ProductProvider>().fetchAllProducts(token: token);
        await context.read<CartProvider>().ensureCartInitialized(token);
      } else {
        print("ProductListScreen: Auth token is null for refresh.");
      }
    }
    return;
  }

  Future<void> _handleAddToCart(BuildContext context, String productId, int quantity) async {
    final authProvider = context.read<AuthProvider>();
    final cartProvider = context.read<CartProvider>();

    if (!authProvider.isAuthenticated || authProvider.authToken == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng đăng nhập để thêm vào giỏ hàng.'), backgroundColor: Colors.orange),
        );
      }
      return;
    }

    if (!cartProvider.isCartInitialized) {
      print("ProductListScreen: Cart ID chưa có hoặc chưa initialized, đang thử đảm bảo khởi tạo...");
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

    print("ProductListScreen: Gọi CartProvider.addItemToCart - ProductID: $productId, Quantity: $quantity");
    final success = await cartProvider.addItemToCart(
      authProvider.authToken!,
      productId,
      quantity,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã thêm sản phẩm vào giỏ!'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(cartProvider.addItemErrorMessage ?? 'Thêm vào giỏ thất bại.'), backgroundColor: Colors.red),
        );
      }
    }
    return;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: Consumer<ProductProvider>(
        builder: (ctx, productProvider, child) {
          if (!authProvider.isAuthenticated &&
              productProvider.products.isEmpty &&
              productProvider.productListState != ProductListState.loading &&
              productProvider.productListState != ProductListState.initial) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.login, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Vui lòng đăng nhập để xem sản phẩm.'),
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

          switch (productProvider.productListState) {
            case ProductListState.loading:
            case ProductListState.initial:
              if (productProvider.products.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              break;
            case ProductListState.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'Lỗi khi tải dữ liệu sản phẩm:',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        productProvider.productListErrorMessage ?? "Đã xảy ra lỗi không xác định.",
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Thử lại'),
                        onPressed: () => _refreshProducts(context),
                      ),
                    ],
                  ),
                ),
              );
            case ProductListState.loaded:
              break;
          }

          if (productProvider.productListState == ProductListState.loaded && productProvider.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Không có sản phẩm nào để hiển thị.'),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tải lại'),
                    onPressed: () => _refreshProducts(context),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => _refreshProducts(context),
            child: GridView.builder(
              padding: const EdgeInsets.all(8.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8.0,
                mainAxisSpacing: 8.0,
                childAspectRatio: 1 / 1.5,
              ),
              itemCount: productProvider.products.length,
              itemBuilder: (ctx, index) {
                final product = productProvider.products[index];
                return ProductCard(
                  product: product,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ProductDetailScreen(productId: product.id),
                      ),
                    );
                  },
                  onAddToCartPressed: (productId, quantity) => _handleAddToCart(context, productId, quantity),
                );
              },
            ),
          );
        },
      ),
    );
  }
}