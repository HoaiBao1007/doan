// File: lib/presentation/screens/products_by_category_screen.dart
import 'package:flutter/material.dart';
import 'package:hyper_buy/data/models/product.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart'; // Đảm bảo ProductCard đã được tạo
import 'product_detail_screen.dart';

class ProductsByCategoryScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const ProductsByCategoryScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<ProductsByCategoryScreen> createState() => _ProductsByCategoryScreenState();
}

class _ProductsByCategoryScreenState extends State<ProductsByCategoryScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      // Gọi clear ở đây đảm bảo mỗi lần vào màn hình này với categoryId mới,
      // state của provider cho productsByCategory là sạch.
      // Tuy nhiên, logic trong ProductProvider đã xử lý việc clear khi categoryId thay đổi.
      // context.read<ProductProvider>().clearProductsByCategory();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadProducts(isRefresh: true); // Tải lần đầu như một lần refresh
        }
      });
      _isInitialized = true;
    }
  }

  Future<void> _loadProducts({bool isRefresh = false, bool loadMore = false}) async {
    final authProvider = context.read<AuthProvider>();
    final productProvider = context.read<ProductProvider>();

    if (!authProvider.isAuthenticated || authProvider.authToken == null) {
      print("ProductsByCategoryScreen: Chưa đăng nhập.");
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng đăng nhập để xem sản phẩm.')),
        );
      }
      return;
    }

    int pageToFetch = 0;
    if (loadMore) {
      // Chỉ load more nếu không phải trang cuối và không đang loading
      if (productProvider.isLastByCatPage || productProvider.productsByCatState == ProductListState.loading) {
        return;
      }
      pageToFetch = productProvider.currentByCatPage + 1;
    } else if (isRefresh) {
      // Khi refresh, luôn tải từ trang 0
      // ProductProvider sẽ tự động clear danh sách cũ nếu categoryId thay đổi hoặc nếu là lần fetch đầu cho categoryId đó
      pageToFetch = 0;
    } else { // Lần tải đầu tiên (không phải refresh, không phải load more)
      if (productProvider.productsByCategory.isNotEmpty && productProvider.currentFetchingCategoryId == widget.categoryId) {
        // Đã có dữ liệu cho category này, không cần làm gì thêm
        return;
      }
      pageToFetch = 0; // Tải lại từ đầu nếu chưa có data cho category này
    }


    await productProvider.fetchProductsByCategoryId(
      categoryId: widget.categoryId,
      token: authProvider.authToken!,
      page: pageToFetch,
      loadMore: loadMore && !isRefresh, // Chỉ đúng loadMore khi không phải là refresh
    );
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300 && // Gần cuối danh sách
        context.read<ProductProvider>().productsByCatState != ProductListState.loading && // Không đang tải
        !context.read<ProductProvider>().isLastByCatPage // Chưa phải trang cuối
    ) {
      print("ProductsByCategoryScreen: Scrolling near bottom, loading more products...");
      _loadProducts(loadMore: true);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    // Không cần clear ở đây nếu logic trong ProductProvider đã xử lý khi categoryId thay đổi
    // hoặc khi màn hình CategoriesScreen gọi clearProductsByCategory trước khi navigate.
    super.dispose();
  }

  Future<void> _handleAddToCart(BuildContext scaffoldContext, String productId, int quantity) async {
    final authProvider = Provider.of<AuthProvider>(scaffoldContext, listen: false);
    final cartProvider = Provider.of<CartProvider>(scaffoldContext, listen: false);

    if (!authProvider.isAuthenticated || authProvider.authToken == null) {
      ScaffoldMessenger.of(scaffoldContext).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để thêm vào giỏ hàng.'), backgroundColor: Colors.orange),
      );
      return;
    }

    // Đảm bảo giỏ hàng đã được khởi tạo (nếu cần)
    if (!cartProvider.isCartInitialized) {
      await cartProvider.ensureCartInitialized(authProvider.authToken!);
      if (!cartProvider.isCartInitialized && mounted) {
        ScaffoldMessenger.of(scaffoldContext).showSnackBar(
          SnackBar(content: Text(cartProvider.cartErrorMessage ?? 'Không thể khởi tạo giỏ hàng.'), backgroundColor: Colors.red),
        );
        return;
      }
    }

    final success = await cartProvider.addItemToCart(
      authProvider.authToken!,
      productId,
      quantity,
    );

    if (mounted) {
      ScaffoldMessenger.of(scaffoldContext).showSnackBar(
        SnackBar(
          content: Text(success ? 'Đã thêm sản phẩm vào giỏ!' : (cartProvider.addItemErrorMessage ?? 'Thêm vào giỏ thất bại.')),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
      ),
      body: Builder(builder: (scaffoldContext) {
        if (!authProvider.isAuthenticated) {
          return const Center(child: Text('Vui lòng đăng nhập để xem sản phẩm.'));
        }

        // Nếu categoryId của provider không khớp với categoryId của widget này
        // (ví dụ: người dùng back nhanh và provider chưa kịp clear/fetch cho category mới)
        // thì hiển thị loading để chờ provider cập nhật.
        if (productProvider.currentFetchingCategoryId != widget.categoryId && productProvider.productsByCatState != ProductListState.loading) {
          // Nếu trạng thái không phải loading và category ID không khớp, có thể trigger lại việc load.
          // Điều này thường xảy ra nếu màn hình được tạo lại mà `didChangeDependencies` không được gọi đúng lúc
          // hoặc state bị thay đổi từ bên ngoài. An toàn nhất là hiển thị loading.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if(mounted) _loadProducts(isRefresh: true);
          });
          return const Center(child: CircularProgressIndicator(key: ValueKey("category_mismatch_loading")));
        }


        Widget content;
        switch (productProvider.productsByCatState) {
          case ProductListState.loading:
            content = productProvider.productsByCategory.isEmpty
                ? const Center(child: CircularProgressIndicator(key: ValueKey("loading_empty")))
                : _buildProductGrid(productProvider.productsByCategory, true, scaffoldContext); // Hiển thị lưới cũ + loading dưới
            break;
          case ProductListState.error:
            content = Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      'Lỗi khi tải sản phẩm:',
                      style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      productProvider.productsByCatErrorMessage ?? "Đã xảy ra lỗi không xác định.",
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Thử lại'),
                      onPressed: () => _loadProducts(isRefresh: true),
                    )
                  ],
                ),
              ),
            );
            break;
          case ProductListState.loaded:
          case ProductListState.initial: // Coi initial như loaded nếu có data, nếu không sẽ là empty
            if (productProvider.productsByCategory.isEmpty && productProvider.productsByCatState == ProductListState.loaded) {
              content = Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.search_off, size: 48, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text('Không có sản phẩm nào trong danh mục "${widget.categoryName}".', textAlign: TextAlign.center,),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tải lại'),
                      onPressed: () => _loadProducts(isRefresh: true),
                    )
                  ],
                ),
              );
            } else {
              content = _buildProductGrid(productProvider.productsByCategory, false, scaffoldContext);
            }
            break;
        }
        return RefreshIndicator(
          onRefresh: () => _loadProducts(isRefresh: true),
          child: content,
        );
      }),
    );
  }

  Widget _buildProductGrid(List<Product> products, bool isLoadingMore, BuildContext scaffoldContext) {
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            key: const PageStorageKey<String>('productsByCategoryGrid'), // Giữ vị trí scroll
            controller: _scrollController,
            padding: const EdgeInsets.all(12.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65, // Điều chỉnh cho phù hợp với ProductCard
              crossAxisSpacing: 12.0,
              mainAxisSpacing: 12.0,
            ),
            itemCount: products.length,
            itemBuilder: (ctx, index) {
              final product = products[index];
              return ProductCard(
                product: product,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(productId: product.id),
                    ),
                  );
                },
                // Chuyển productId từ int sang String nếu CartProvider yêu cầu
                onAddToCartPressed: (productId, quantity) => _handleAddToCart(scaffoldContext, productId.toString(), quantity),
              );
            },
          ),
        ),
        if (isLoadingMore && products.isNotEmpty) // Chỉ hiển thị loading more nếu có sản phẩm và đang trong trạng thái loading
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator(key: ValueKey("loading_more"))),
          ),
      ],
    );
  }
}