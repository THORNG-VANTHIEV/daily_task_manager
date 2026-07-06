import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class CreateCategory {
  final CategoryRepository _repository;
  CreateCategory(this._repository);

  Future<int> call(CategoryEntity category) =>
      _repository.createCategory(category);
}
