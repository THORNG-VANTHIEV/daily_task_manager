import 'package:get/get.dart';

import '../../../domain/usecases/get_all_tasks.dart';

class DashboardController extends GetxController {
  final GetAllTasks getAllTasks;

  DashboardController({required this.getAllTasks});

  final RxInt totalTasks = 0.obs;
  final RxInt completedTasks = 0.obs;
  final RxInt pendingTasks = 0.obs;
  final RxDouble completionRate = 0.0.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  Future<void> loadStats() async {
    isLoading.value = true;
    try {
      final tasks = await getAllTasks();
      totalTasks.value = tasks.length;
      completedTasks.value = tasks.where((t) => t.isCompleted).length;
      pendingTasks.value = tasks.where((t) => !t.isCompleted).length;
      completionRate.value = tasks.isEmpty
          ? 0.0
          : (completedTasks.value / totalTasks.value * 100);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load stats: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
