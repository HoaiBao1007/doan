// File: lib/presentation/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:hyper_buy/data/models/product.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart'; // Đảm bảo bạn đã có widget này
import 'product_detail_screen.dart'; // Đảm bảo bạn đã có màn hình này
import '../providers/cart_provider.dart'; // Import CartProvider

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _keywordController = TextEditingController();
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final _formKey = GlobalKey<FormState>();

  String? _selectedSortOption;
  final List<DropdownMenuItem<String>> _sortOptions = [
    const DropdownMenuItem(value: null, child: Text("Mặc định")),
    const DropdownMenuItem(
        value: "price,asc", child: Text("Giá: Thấp đến Cao")),
    const DropdownMenuItem(
        value: "price,desc", child: Text("Giá: Cao đến Thấp")),
    const DropdownMenuItem(value: "name,asc", child: Text("Tên: A-Z")),
    const DropdownMenuItem(value: "name,desc", child: Text("Tên: Z-A")),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) { // Kiểm tra mounted trước khi truy cập context
        Provider
            .of<ProductProvider>(context, listen: false)
            .clearSearchResults();
      }
    });
  }

  void _onScroll() {
    final productProvider = context.read<ProductProvider>();
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300 &&
        productProvider.searchResultState != ProductListState.loading &&
        !productProvider.isLastSearchPage) {
      print(
          "SearchScreen: Scrolling near bottom, loading more search results...");
      _performSearch(loadMore: true);
    }
  }

  Future<void> _performSearch({bool loadMore = false}) async {
    // Thêm async
    FocusScope.of(context).unfocus();

    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isAuthenticated || authProvider.authToken == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng đăng nhập để tìm kiếm.')),
        );
      }
      return; // Thêm return để đảm bảo hàm kết thúc
    }

    final productProvider = context.read<ProductProvider>();
    final keyword = _keywordController.text.trim();
    final minPriceText = _minPriceController.text.trim();
    final maxPriceText = _maxPriceController.text.trim();

    double? minPrice = double.tryParse(minPriceText);
    double? maxPrice = double.tryParse(maxPriceText);

    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Giá tối thiểu không được lớn hơn giá tối đa.')),
        );
      }
      return; // Thêm return
    }

    int pageToFetch = loadMore ? productProvider.currentSearchPage + 1 : 0;

    // executeSearchProducts đã là async và trả về Future<void>
    await productProvider.executeSearchProducts(
      keyword: keyword.isEmpty && !loadMore ? null : keyword,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sort: _selectedSortOption,
      token: authProvider.authToken!,
      page: pageToFetch,
      loadMore: loadMore,
    );
    // Không cần return tường minh ở đây vì productProvider.executeSearchProducts đã là Future<void>
  }

  @override
  void dispose() {
    _keywordController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tìm Kiếm Sản Phẩm'),
          actions: [
            if (productProvider.searchResults.isNotEmpty ||
                _keywordController.text.isNotEmpty ||
                _minPriceController.text.isNotEmpty ||
                _maxPriceController.text.isNotEmpty ||
                _selectedSortOption != null)
              IconButton(
                icon: const Icon(Icons.clear_all),
                tooltip: 'Xóa bộ lọc và kết quả',
                onPressed: () {
                  _keywordController.clear();
                  _minPriceController.clear();
                  _maxPriceController.clear();
                  setState(() {
                    _selectedSortOption = null;
                  });
                  productProvider.clearSearchResults();
                },
              )
          ],
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildSearchInputFields(context),
              Expanded(
                  child: _buildSearchResultsView(
                      productProvider, theme, context)
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchInputFields(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _keywordController,
            decoration: InputDecoration(
              labelText: 'Tên sản phẩm',
              hintText: 'Ví dụ: Laptop Asus',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8)),
              prefixIcon: const Icon(Icons.title),
              suffixIcon: _keywordController.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _keywordController.clear();
                },
              )
                  : null,
            ),
            textInputAction: TextInputAction.search,
            onFieldSubmitted: (_) => _performSearch(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _minPriceController,
                  decoration: InputDecoration(
                    labelText: 'Giá từ (VNĐ)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: false),
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _maxPriceController,
                  decoration: InputDecoration(
                    labelText: 'Giá đến (VNĐ)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.money_off),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: false),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _performSearch(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                      labelText: 'Sắp xếp',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      prefixIcon: const Icon(Icons.sort),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 15)
                  ),
                  value: _selectedSortOption,
                  items: _sortOptions,
                  onChanged: (value) {
                    setState(() {
                      _selectedSortOption = value;
                    });
                  },
                  isExpanded: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.search, size: 20),
                  label: const Text('Tìm'),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 15),
                      textStyle: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                  onPressed: () => _performSearch(),
                ),
              ),
            ],
          ),
          const Divider(height: 16, thickness: 1),
        ],
      ),
    );
  }

  Widget _buildSearchResultsView(ProductProvider productProvider,
      ThemeData theme, BuildContext scaffoldContext) {
    Widget content;
    switch (productProvider.searchResultState) {
      case ProductListState.loading:
        content = productProvider.searchResults.isEmpty
            ? const Center(child: CircularProgressIndicator(
            key: ValueKey("loading_empty_search")))
            : _buildProductGrid(
            productProvider.searchResults, true, scaffoldContext);
        break;
      case ProductListState.error:
        content = Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Lỗi khi tìm kiếm:',
                  style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.red), textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  productProvider.searchErrorMessage ??
                      "Đã xảy ra lỗi không xác định. Vui lòng thử lại.",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                  onPressed: () => _performSearch(),
                )
              ],
            ),
          ),
        );
        break;
      case ProductListState.loaded:
        if (productProvider.searchResults.isEmpty) {
          content = const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded, size: 60, color: Colors.grey),
                SizedBox(height: 16),
                Text('Không tìm thấy sản phẩm nào.',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                  textAlign: TextAlign.center,),
                SizedBox(height: 8),
                Text('Vui lòng thử với từ khóa hoặc bộ lọc khác.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center),
              ],
            ),
          );
        } else {
          content = _buildProductGrid(
              productProvider.searchResults, false, scaffoldContext);
        }
        break;
      case ProductListState.initial:
        content = const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.manage_search_rounded, size: 60, color: Colors.grey),
              SizedBox(height: 16),
              Text('Nhập thông tin để tìm kiếm sản phẩm.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
                textAlign: TextAlign.center,),
            ],
          ),
        );
        break;
    }
    return content;
  }

  Widget _buildProductGrid(List<Product> products, bool isLoadingMore,
      BuildContext scaffoldContext) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            key: const PageStorageKey<String>('searchResultsGrid'),
            controller: _scrollController,
            padding: const EdgeInsets.all(12.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.62,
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
                      builder: (context) =>
                          ProductDetailScreen(productId: product.id),
                    ),
                  );
                },
                // SỬA Ở ĐÂY: Đảm bảo onAddToCartPressed là async và có return tường minh nếu cần
                onAddToCartPressed: (productId, quantity) async { // Thêm async
                  print(
                      'SearchScreen: Add to cart pressed for product ID $productId');
                  // Gọi hàm xử lý thêm vào giỏ hàng thực sự
                  await _handleAddToCart(
                      scaffoldContext, productId.toString(), quantity,
                      authProvider, cartProvider);
                  // return; // Không cần return tường minh ở đây nếu hàm gọi đã là Future<void>
                },
              );
            },
          ),
        ),
        if (isLoadingMore && products.isNotEmpty)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator(
                key: ValueKey("loading_more_search"))),
          ),
      ],
    );
  }

  // HÀM XỬ LÝ THÊM VÀO GIỎ HÀNG
  Future<void> _handleAddToCart(BuildContext scaffoldContext,
      // Sử dụng context từ builder của GridView
      String productId,
      int quantity,
      AuthProvider authProvider,
      CartProvider cartProvider) async {
    if (!authProvider.isAuthenticated || authProvider.authToken == null) {
      if (mounted) { // Kiểm tra mounted trước khi dùng context của State
        ScaffoldMessenger.of(scaffoldContext).showSnackBar(
          const SnackBar(
              content: Text('Vui lòng đăng nhập để thêm vào giỏ hàng.'),
              backgroundColor: Colors.orange),
        );
      }
      return; // Thêm return
    }

    if (!cartProvider.isCartInitialized) {
      print(
          "SearchScreen: Cart ID chưa có hoặc chưa initialized, đang thử đảm bảo khởi tạo...");
      final cartId = await cartProvider.ensureCartInitialized(
          authProvider.authToken!);
      if ((cartId == null || cartId.isEmpty) && mounted) {
        ScaffoldMessenger.of(scaffoldContext).showSnackBar(
          SnackBar(content: Text(cartProvider.cartErrorMessage ??
              'Không thể khởi tạo giỏ hàng. Vui lòng thử lại.'),
              backgroundColor: Colors.red),
        );
        return; // Thêm return
      }
    }

    print(
        "SearchScreen: Gọi CartProvider.addItemToCart - ProductID: $productId, Quantity: $quantity");
    final success = await cartProvider.addItemToCart(
      authProvider.authToken!,
      productId,
      quantity,
    );

    if (mounted) {
      ScaffoldMessenger.of(scaffoldContext).showSnackBar(
        SnackBar(
          content: Text(success ? 'Đã thêm sản phẩm vào giỏ!' : (cartProvider
              .addItemErrorMessage ?? 'Thêm vào giỏ thất bại.')),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
    // Không cần return tường minh ở đây vì các nhánh đều có return hoặc hàm gọi là Future<void>
  }
}