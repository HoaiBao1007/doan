// File: lib/data/repositories/category_repository.dart
import '../datasources/remote/category_api_service.dart';
import '../models/category.dart';

class CategoryRepository {
  final CategoryApiService _categoryApiService;

  CategoryRepository({CategoryApiService? categoryApiService})
      : _categoryApiService = categoryApiService ?? CategoryApiService();

  Future<List<Category>> getAllCategories(String token) async {
    return await _categoryApiService.getAllCategories(token);
  }
}
