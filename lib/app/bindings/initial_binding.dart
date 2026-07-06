import 'package:get/get.dart';

import '../../data/database/database_helper.dart';
import '../../data/datasources/task_local_datasource.dart';
import '../../data/datasources/category_local_datasource.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/services/notification_service.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/get_all_tasks.dart';
import '../../domain/usecases/get_task_by_id.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/update_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/complete_task.dart';
import '../../domain/usecases/get_all_categories.dart';
import '../../domain/usecases/create_category.dart';
import '../../domain/usecases/update_category.dart';
import '../../domain/usecases/delete_category.dart';
import '../../presentation/home/controllers/task_controller.dart';
import '../../presentation/home/controllers/dashboard_controller.dart';
import '../../presentation/category/category_controller.dart';

class InitialBinding implements Bindings {
  @override
  void dependencies() {
    // ── Infrastructure ───────────────────────────────────────────────────
    Get.lazyPut<DatabaseHelper>(() => DatabaseHelper(), fenix: true);
    Get.lazyPut<NotificationService>(() => NotificationService(), fenix: true);

    // ── Data sources ─────────────────────────────────────────────────────
    Get.lazyPut<TaskLocalDatasource>(
      () => TaskLocalDatasource(Get.find<DatabaseHelper>()),
      fenix: true,
    );
    Get.lazyPut<CategoryLocalDatasource>(
      () => CategoryLocalDatasource(Get.find<DatabaseHelper>()),
      fenix: true,
    );

    // ── Repositories (interface → impl) ──────────────────────────────────
    Get.lazyPut<TaskRepository>(
      () => TaskRepositoryImpl(Get.find<TaskLocalDatasource>()),
      fenix: true,
    );
    Get.lazyPut<CategoryRepository>(
      () => CategoryRepositoryImpl(Get.find<CategoryLocalDatasource>()),
      fenix: true,
    );

    // ── Use-cases ────────────────────────────────────────────────────────
    Get.lazyPut(() => GetAllTasks(Get.find<TaskRepository>()), fenix: true);
    Get.lazyPut(() => GetTaskById(Get.find<TaskRepository>()), fenix: true);
    Get.lazyPut(() => CreateTask(Get.find<TaskRepository>()), fenix: true);
    Get.lazyPut(() => UpdateTask(Get.find<TaskRepository>()), fenix: true);
    Get.lazyPut(() => DeleteTask(Get.find<TaskRepository>()), fenix: true);
    Get.lazyPut(() => CompleteTask(Get.find<TaskRepository>()), fenix: true);
    Get.lazyPut(
        () => GetAllCategories(Get.find<CategoryRepository>()), fenix: true);
    Get.lazyPut(
        () => CreateCategory(Get.find<CategoryRepository>()), fenix: true);
    Get.lazyPut(
        () => UpdateCategory(Get.find<CategoryRepository>()), fenix: true);
    Get.lazyPut(
        () => DeleteCategory(Get.find<CategoryRepository>()), fenix: true);

    // ── Controllers ──────────────────────────────────────────────────────
    Get.lazyPut(
      () => TaskController(
        getAllTasks: Get.find<GetAllTasks>(),
        createTask: Get.find<CreateTask>(),
        updateTask: Get.find<UpdateTask>(),
        deleteTask: Get.find<DeleteTask>(),
        completeTask: Get.find<CompleteTask>(),
        notificationService: Get.find<NotificationService>(),
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => DashboardController(getAllTasks: Get.find<GetAllTasks>()),
      fenix: true,
    );
    Get.lazyPut(
      () => CategoryController(
        getAllCategories: Get.find<GetAllCategories>(),
        createCategory: Get.find<CreateCategory>(),
        updateCategory: Get.find<UpdateCategory>(),
        deleteCategory: Get.find<DeleteCategory>(),
      ),
      fenix: true,
    );
  }
}
