import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDatasource _datasource;

  CategoryRepositoryImpl(this._datasource);

  @override
  Future<List<CategoryEntity>> getAllCategories() =>
      _datasource.getAllCategories();

  @override
  Future<int> createCategory(CategoryEntity category) =>
      _datasource.createCategory(CategoryModel.fromEntity(category));

  @override
  Future<void> updateCategory(CategoryEntity category) =>
      _datasource.updateCategory(CategoryModel.fromEntity(category));

  @override
  Future<void> deleteCategory(int id) => _datasource.deleteCategory(id);
}
