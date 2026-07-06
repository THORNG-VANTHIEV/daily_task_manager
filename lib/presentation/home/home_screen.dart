import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../home/controllers/task_controller.dart';
import '../home/controllers/dashboard_controller.dart';
import 'views/task_list_view.dart';
import 'views/dashboard_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskController = Get.find<TaskController>();
    final dashController = Get.find<DashboardController>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Daily Tasks'),
          actions: [
            IconButton(
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              tooltip: 'Toggle Theme',
              onPressed: () {
                Get.changeThemeMode(
                  Get.isDarkMode ? ThemeMode.light : ThemeMode.dark,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.category_outlined),
              tooltip: 'Categories',
              onPressed: () => Get.toNamed(AppRoutes.category),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.checklist_rounded), text: 'Tasks'),
              Tab(icon: Icon(Icons.bar_chart_rounded), text: 'Dashboard'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            TaskListView(controller: taskController),
            DashboardView(controller: dashController),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'add_task_fab',
          onPressed: () async {
            await Get.toNamed(AppRoutes.addTask);
            taskController.loadTasks();
            dashController.loadStats();
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Task'),
        ),
      ),
    );
  }
}
