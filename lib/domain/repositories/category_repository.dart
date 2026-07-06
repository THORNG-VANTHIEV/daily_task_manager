import '../entities/category_entity.dart';

/// Abstract repository interface for the category domain.
abstract class CategoryRepository {
  Future<List<CategoryEntity>> getAllCategories();
  Future<int> createCategory(CategoryEntity category);
  Future<void> updateCategory(CategoryEntity category);
  Future<void> deleteCategory(int id);
}
