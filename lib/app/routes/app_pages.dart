import 'package:get/get.dart';

import '../../presentation/splash/splash_screen.dart';
import '../../presentation/home/home_screen.dart';
import '../../presentation/add_task/add_task_screen.dart';
import '../../presentation/edit_task/edit_task_screen.dart';
import '../../presentation/task_detail/task_detail_screen.dart';
import '../../presentation/category/category_screen.dart';
import '../bindings/initial_binding.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: InitialBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.addTask,
      page: () => const AddTaskScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.editTask,
      page: () => const EditTaskScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.taskDetail,
      page: () => const TaskDetailScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.category,
      page: () => const CategoryScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
  ];
}
