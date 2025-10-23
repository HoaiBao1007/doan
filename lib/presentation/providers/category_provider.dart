// File: lib/presentation/providers/category_provider.dart
import 'package:flutter/foundation.dart';
// SỬA Ở ĐÂY: Sử dụng tiền tố 'app_category_model' khi import
import '../../data/models/category.dart' as app_category_model;
import '../../data/repositories/category_repository.dart';

enum CategoryListState { initial, loading, loaded, error }

class CategoryProvider with ChangeNotifier {
  final CategoryRepository _categoryRepository;

  CategoryProvider({CategoryRepository? categoryRepository})
      : _categoryRepository = categoryRepository ?? CategoryRepository();

  CategoryListState _categoryListState = CategoryListState.initial;
  // SỬA Ở ĐÂY: Sử dụng kiểu dữ liệu với tiền tố
  List<app_category_model.Category> _categories = [];
  String? _categoryListErrorMessage;

  CategoryListState get categoryListState => _categoryListState;
  // SỬA Ở ĐÂY: Kiểu trả về của getter cũng cần khớp
  List<app_category_model.Category> get categories => _categories;
  String? get categoryListErrorMessage => _categoryListErrorMessage;

  Future<void> fetchAllCategories({required String token}) async {
    print("CategoryProvider: Đang fetch tất cả danh mục...");
    _categoryListState = CategoryListState.loading;
    _categoryListErrorMessage = null;
    notifyListeners();

    try {
      // Hàm từ repository cần đảm bảo trả về List<app_category_model.Category>
      // Nếu CategoryRepository cũng bị lỗi tương tự, cần sửa cả ở đó.
      // Giả sử _categoryRepository.getAllCategories(token) đã trả về đúng kiểu.
      _categories = await _categoryRepository.getAllCategories(token);
      _categoryListState = CategoryListState.loaded;
      print("CategoryProvider: Fetch danh mục thành công. Số lượng: ${_categories.length}");
      notifyListeners();
    } catch (e) {
      print('CategoryProvider: Lỗi khi fetch danh mục - $e');
      _categoryListErrorMessage = e.toString();
      _categoryListState = CategoryListState.error;
      _categories = [];
      notifyListeners();
    }
    return; // Thêm return để giải quyết cảnh báo Future<void>
  }

  void clearCategories() {
    _categories = [];
    _categoryListState = CategoryListState.initial;
    _categoryListErrorMessage = null;
    notifyListeners();
  }
}
