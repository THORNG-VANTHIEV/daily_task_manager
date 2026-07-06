import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:daily_task_manager/domain/entities/category_entity.dart';
import 'package:daily_task_manager/domain/repositories/category_repository.dart';
import 'package:daily_task_manager/domain/usecases/get_all_categories.dart';
import 'package:daily_task_manager/domain/usecases/create_category.dart';
import 'package:daily_task_manager/domain/usecases/delete_category.dart';

// Manual mock — no code generation required
class MockCategoryRepository extends Mock implements CategoryRepository {
  @override
  Future<List<CategoryEntity>> getAllCategories() =>
      super.noSuchMethod(
        Invocation.method(#getAllCategories, []),
        returnValue: Future.value(<CategoryEntity>[]),
      );

  @override
  Future<int> createCategory(CategoryEntity category) =>
      super.noSuchMethod(
        Invocation.method(#createCategory, [category]),
        returnValue: Future.value(0),
      );

  @override
  Future<void> updateCategory(CategoryEntity category) =>
      super.noSuchMethod(
        Invocation.method(#updateCategory, [category]),
        returnValue: Future<void>.value(),
      );

  @override
  Future<void> deleteCategory(int id) =>
      super.noSuchMethod(
        Invocation.method(#deleteCategory, [id]),
        returnValue: Future<void>.value(),
      );
}

void main() {
  late MockCategoryRepository mockRepo;
  late GetAllCategories getAllCategories;
  late CreateCategory createCategory;
  late DeleteCategory deleteCategory;

  const testCategory = CategoryEntity(id: 1, name: 'Work');

  setUp(() {
    mockRepo = MockCategoryRepository();
    getAllCategories = GetAllCategories(mockRepo);
    createCategory = CreateCategory(mockRepo);
    deleteCategory = DeleteCategory(mockRepo);
  });

  group('GetAllCategories', () {
    test('returns categories from repository', () async {
      when(mockRepo.getAllCategories())
          .thenAnswer((_) async => [testCategory]);

      final result = await getAllCategories();

      expect(result, [testCategory]);
      verify(mockRepo.getAllCategories()).called(1);
    });
  });

  group('CreateCategory', () {
    test('creates category and returns id', () async {
      when(mockRepo.createCategory(testCategory))
          .thenAnswer((_) async => 1);

      final id = await createCategory(testCategory);

      expect(id, 1);
      verify(mockRepo.createCategory(testCategory)).called(1);
    });
  });

  group('DeleteCategory', () {
    test('deletes category by id', () async {
      when(mockRepo.deleteCategory(1)).thenAnswer((_) async {});

      await deleteCategory(1);

      verify(mockRepo.deleteCategory(1)).called(1);
    });
  });
}
