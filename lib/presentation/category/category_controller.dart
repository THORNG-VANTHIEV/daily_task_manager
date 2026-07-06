import 'package:get/get.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/usecases/get_all_categories.dart';
import '../../../domain/usecases/create_category.dart';
import '../../../domain/usecases/update_category.dart';
import '../../../domain/usecases/delete_category.dart';

class CategoryController extends GetxController {
  final GetAllCategories getAllCategories;
  final CreateCategory createCategory;
  final UpdateCategory updateCategory;
  final DeleteCategory deleteCategory;

  CategoryController({
    required this.getAllCategories,
    required this.createCategory,
    required this.updateCategory,
    required this.deleteCategory,
  });

  final RxList<CategoryEntity> categories = <CategoryEntity>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoading.value = true;
    try {
      final result = await getAllCategories();
      categories.assignAll(result);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load categories: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addCategory(String name) async {
    if (name.trim().isEmpty) return;
    try {
      final entity = CategoryEntity(name: name.trim());
      final id = await createCategory(entity);
      categories.add(entity.copyWith(id: id));
    } catch (e) {
      Get.snackbar('Error', 'Failed to add category: $e');
    }
  }

  Future<void> editCategory(CategoryEntity category, String newName) async {
    if (newName.trim().isEmpty) return;
    try {
      final updated = category.copyWith(name: newName.trim());
      await updateCategory(updated);
      final idx = categories.indexWhere((c) => c.id == category.id);
      if (idx != -1) categories[idx] = updated;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update category: $e');
    }
  }

  Future<void> removeCategory(int id) async {
    try {
      await deleteCategory(id);
      categories.removeWhere((c) => c.id == id);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete category: $e');
    }
  }

  List<String> get categoryNames => categories.map((c) => c.name).toList();
}
