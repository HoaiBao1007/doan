// File: lib/presentation/screens/categories_screen.dart
import 'package:flutter/material.dart';
import 'package:hyper_buy/presentation/providers/product_provider.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/category.dart' show Category; // Sử dụng show để chỉ lấy Category
// THÊM IMPORT CHO MÀN HÌNH MỚI
import './products_by_category_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final authProvider = context.read<AuthProvider>();
          if (authProvider.isAuthenticated && authProvider.authToken != null) {
            // Đảm bảo không gọi fetchAllCategories liên tục nếu đã có dữ liệu và state là loaded
            final categoryProvider = context.read<CategoryProvider>();
            if(categoryProvider.categoryListState != CategoryListState.loaded && categoryProvider.categoryListState != CategoryListState.loading) {
              categoryProvider.fetchAllCategories(token: authProvider.authToken!);
            }
          } else {
            print("CategoriesScreen: Chưa đăng nhập, không thể tải danh mục.");
            // Có thể clear danh mục nếu người dùng logout
            // context.read<CategoryProvider>().clearCategories();
          }
        }
      });
      _isInitialized = true;
    }
  }

  Future<void> _refreshCategories(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isAuthenticated && authProvider.authToken != null) {
      // Clear danh mục cũ trước khi tải mới để có hiệu ứng loading
      context.read<CategoryProvider>().clearCategories();
      await context.read<CategoryProvider>().fetchAllCategories(token: authProvider.authToken!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh Mục Sản Phẩm'),
      ),
      body: Builder( // Sử dụng Builder để có context đúng cho RefreshIndicator và SnackBar
        builder: (BuildContext scaffoldContext) {
          if (!authProvider.isAuthenticated) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Vui lòng đăng nhập để xem danh mục.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          }

          switch (categoryProvider.categoryListState) {
            case CategoryListState.loading:
            // Nếu danh sách rỗng thì mới hiện loading ở giữa, ngược lại là đang refresh
              if (categoryProvider.categories.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              // Nếu đang refresh (có dữ liệu cũ) thì ListView vẫn hiển thị bên dưới
              break;
            case CategoryListState.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'Lỗi khi tải danh mục:',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        categoryProvider.categoryListErrorMessage ?? "Đã xảy ra lỗi không xác định.",
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Thử lại'),
                        onPressed: () => _refreshCategories(context),
                      )
                    ],
                  ),
                ),
              );
            case CategoryListState.loaded:
            case CategoryListState.initial: // Coi initial như loaded nếu có data, nếu không sẽ là empty
              if (categoryProvider.categories.isEmpty && categoryProvider.categoryListState == CategoryListState.loaded) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.category_outlined, size: 48, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text('Không có danh mục nào để hiển thị.'),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tải lại'),
                        onPressed: () => _refreshCategories(context),
                      )
                    ],
                  ),
                );
              }
              break; // Hiển thị ListView
          }

          // Luôn hiển thị RefreshIndicator và ListView nếu có data hoặc đang refresh
          return RefreshIndicator(
            onRefresh: () => _refreshCategories(context),
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: categoryProvider.categories.length,
              itemBuilder: (ctx, index) {
                final Category category = categoryProvider.categories[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    leading: category.imageUrl != null && category.imageUrl!.isNotEmpty
                        ? CircleAvatar(
                      backgroundImage: NetworkImage(category.imageUrl!),
                      onBackgroundImageError: (exception, stackTrace) {
                        print("Lỗi tải ảnh danh mục: ${category.imageUrl}");
                      },
                      backgroundColor: Colors.grey[200],
                      child: category.imageUrl == null || category.imageUrl!.isEmpty
                          ? const Icon(Icons.category) // Fallback icon
                          : null,
                    )
                        : CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColorLight,
                      child: Icon(Icons.category, color: Theme.of(context).primaryColorDark),
                    ),
                    title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: category.description != null && category.description!.isNotEmpty
                        ? Text(category.description!, maxLines: 2, overflow: TextOverflow.ellipsis)
                        : null,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () {
                      print('Đã nhấn vào danh mục: ${category.name} (ID: ${category.id})');
                      // Quan trọng: Xóa state sản phẩm của danh mục cũ trước khi điều hướng
                      // để không thấy dữ liệu cũ chớp nhoáng ở màn hình mới
                      context.read<ProductProvider>().clearProductsByCategory();

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProductsByCategoryScreen(
                            categoryId: category.id,
                            categoryName: category.name,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}