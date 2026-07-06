import 'package:get/get.dart';

import '../../../domain/entities/task_entity.dart';
import '../../../domain/entities/task_priority.dart';
import '../../../domain/usecases/get_all_tasks.dart';
import '../../../domain/usecases/create_task.dart';
import '../../../domain/usecases/update_task.dart';
import '../../../domain/usecases/delete_task.dart';
import '../../../domain/usecases/complete_task.dart';
import '../../../data/services/notification_service.dart';
import 'dashboard_controller.dart';

enum SortBy { dueDate, priority, createdDate }

enum FilterStatus { all, completed, pending }

class TaskController extends GetxController {
  final GetAllTasks getAllTasks;
  final CreateTask createTask;
  final UpdateTask updateTask;
  final DeleteTask deleteTask;
  final CompleteTask completeTask;
  final NotificationService notificationService;

  TaskController({
    required this.getAllTasks,
    required this.createTask,
    required this.updateTask,
    required this.deleteTask,
    required this.completeTask,
    required this.notificationService,
  });

  // ── State ────────────────────────────────────────────────────────────────
  final RxList<TaskEntity> _allTasks = <TaskEntity>[].obs;
  final RxList<TaskEntity> filteredTasks = <TaskEntity>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final Rx<FilterStatus> filterStatus = FilterStatus.all.obs;
  final Rx<TaskPriority?> filterPriority = Rx<TaskPriority?>(null);
  final RxString filterCategory = ''.obs;
  final Rx<SortBy> sortBy = SortBy.createdDate.obs;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
    // Reactively refilter on any state change
    ever(searchQuery, (_) => _applyFilters());
    ever(filterStatus, (_) => _applyFilters());
    ever(filterPriority, (_) => _applyFilters());
    ever(filterCategory, (_) => _applyFilters());
    ever(sortBy, (_) => _applyFilters());
  }

  // ── Load ─────────────────────────────────────────────────────────────────

  Future<void> loadTasks() async {
    isLoading.value = true;
    try {
      final tasks = await getAllTasks();
      _allTasks.assignAll(tasks);
      _applyFilters();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load tasks: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ── CRUD ─────────────────────────────────────────────────────────────────

  Future<void> addTask(TaskEntity task) async {
    try {
      final id = await createTask(task);
      final newTask = task.copyWith(id: id);
      _allTasks.insert(0, newTask);
      _applyFilters();
      _notifyDashboard();
      await _scheduleNotifications(newTask);
      Get.snackbar('Success', 'Task created!',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to create task: $e');
    }
  }

  Future<void> editTask(TaskEntity task) async {
    try {
      final updated = task.copyWith(updatedAt: DateTime.now());
      await updateTask(updated);
      final idx = _allTasks.indexWhere((t) => t.id == task.id);
      if (idx != -1) _allTasks[idx] = updated;
      _applyFilters();
      _notifyDashboard();
      if (task.id != null) {
        await notificationService.cancelAllRemindersForTask(task.id!);
      }
      await _scheduleNotifications(updated);
      Get.snackbar('Success', 'Task updated!',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update task: $e');
    }
  }

  Future<void> removeTask(int id) async {
    try {
      await deleteTask(id);
      _allTasks.removeWhere((t) => t.id == id);
      _applyFilters();
      _notifyDashboard();
      try {
        await notificationService.cancelAllRemindersForTask(id);
      } catch (_) {}
      Get.snackbar('Deleted', 'Task removed.',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete task: $e');
    }
  }

  Future<void> toggleComplete(TaskEntity task) async {
    try {
      final newStatus = !task.isCompleted;
      await completeTask(task.id!, isCompleted: newStatus);
      final idx = _allTasks.indexWhere((t) => t.id == task.id);
      if (idx != -1) {
        _allTasks[idx] = task.copyWith(isCompleted: newStatus);
      }
      _applyFilters();
      _notifyDashboard();
    } catch (e) {
      Get.snackbar('Error', 'Failed to update status: $e');
    }
  }

  // ── Search / Filter / Sort ───────────────────────────────────────────────

  void setSearch(String query) => searchQuery.value = query;
  void setFilterStatus(FilterStatus status) => filterStatus.value = status;
  void setFilterPriority(TaskPriority? priority) =>
      filterPriority.value = priority;
  void setFilterCategory(String category) => filterCategory.value = category;
  void setSortBy(SortBy sort) => sortBy.value = sort;

  void clearFilters() {
    searchQuery.value = '';
    filterStatus.value = FilterStatus.all;
    filterPriority.value = null;
    filterCategory.value = '';
    sortBy.value = SortBy.createdDate;
  }

  void _applyFilters() {
    List<TaskEntity> result = List.from(_allTasks);

    // Search
    final q = searchQuery.value.toLowerCase().trim();
    if (q.isNotEmpty) {
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q))
          .toList();
    }

    // Status filter
    switch (filterStatus.value) {
      case FilterStatus.completed:
        result = result.where((t) => t.isCompleted).toList();
        break;
      case FilterStatus.pending:
        result = result.where((t) => !t.isCompleted).toList();
        break;
      case FilterStatus.all:
        break;
    }

    // Priority filter
    if (filterPriority.value != null) {
      result =
          result.where((t) => t.priority == filterPriority.value).toList();
    }

    // Category filter
    final cat = filterCategory.value;
    if (cat.isNotEmpty) {
      result = result.where((t) => t.category == cat).toList();
    }

    // Sort
    switch (sortBy.value) {
      case SortBy.dueDate:
        result.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case SortBy.priority:
        result.sort((a, b) => b.priority.value.compareTo(a.priority.value));
        break;
      case SortBy.createdDate:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    filteredTasks.assignAll(result);
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  TaskEntity? getById(int id) {
    try {
      return _allTasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> _scheduleNotifications(TaskEntity task) async {
    await Future.wait([
      notificationService.scheduleTaskReminder(task),
      notificationService.scheduleDueDateReminder(task),
    ]);
  }

  void _notifyDashboard() {
    try {
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().loadStats();
      }
    } catch (_) {}
  }
}
