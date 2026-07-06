import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class GetAllCategories {
  final CategoryRepository _repository;
  GetAllCategories(this._repository);

  Future<List<CategoryEntity>> call() => _repository.getAllCategories();
}
