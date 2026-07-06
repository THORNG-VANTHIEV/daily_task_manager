import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/task_entity.dart';
import '../../app/utils/date_formatter.dart';
import '../../app/routes/app_routes.dart';
import '../../shared/widgets/priority_chip.dart';
import '../../shared/widgets/app_button.dart';
import '../home/controllers/task_controller.dart';
import '../home/controllers/dashboard_controller.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = Get.arguments as int;
    final taskController = Get.find<TaskController>();
    final task = taskController.getById(id);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task Detail')),
        body: const Center(child: Text('Task not found.')),
      );
    }

    return _TaskDetailContent(task: task, taskController: taskController);
  }
}

class _TaskDetailContent extends StatelessWidget {
  final TaskEntity task;
  final TaskController taskController;

  const _TaskDetailContent({
    required this.task,
    required this.taskController,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: () async {
              await Get.toNamed(AppRoutes.editTask, arguments: task.id);
              Get.back();
            },
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: colorScheme.error),
            tooltip: 'Delete',
            onPressed: () => _deleteTask(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Title + completion status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: textTheme.headlineMedium?.copyWith(
                    decoration:
                        task.isCompleted ? TextDecoration.lineThrough : null,
                    color: task.isCompleted
                        ? colorScheme.onSurfaceVariant
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              PriorityChip(priority: task.priority),
            ],
          ),
          const SizedBox(height: 12),
          // Completion badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: (task.isCompleted ? Colors.green : Colors.orange)
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  task.isCompleted
                      ? Icons.check_circle_outline
                      : Icons.radio_button_unchecked,
                  size: 16,
                  color: task.isCompleted ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  task.isCompleted ? 'Completed' : 'Pending',
                  style: TextStyle(
                    color: task.isCompleted ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          // Details list
          _DetailRow(
            icon: Icons.label_outline,
            label: 'Category',
            value: task.category,
          ),
          _DetailRow(
            icon: Icons.calendar_today_outlined,
            label: 'Due Date',
            value: DateFormatter.formatDate(task.dueDate),
            isWarning: !task.isCompleted &&
                DateFormatter.isOverdue(task.dueDate),
          ),
          _DetailRow(
            icon: Icons.notifications_outlined,
            label: 'Reminder',
            value: DateFormatter.formatDateTime(task.reminderTime),
          ),
          _DetailRow(
            icon: Icons.access_time_outlined,
            label: 'Created',
            value: DateFormatter.formatDateTime(task.createdAt),
          ),
          _DetailRow(
            icon: Icons.update_outlined,
            label: 'Updated',
            value: DateFormatter.formatDateTime(task.updatedAt),
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Text('Description', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              task.description,
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 32),
          // Toggle complete button
          AppButton(
            label: task.isCompleted ? 'Mark as Pending' : 'Mark as Complete',
            icon: task.isCompleted
                ? Icons.undo_rounded
                : Icons.check_circle_outline,
            onPressed: () => _toggleComplete(context),
            variant: task.isCompleted
                ? AppButtonVariant.outline
                : AppButtonVariant.primary,
          ),
        ],
      ),
    );
  }

  Future<void> _toggleComplete(BuildContext context) async {
    await taskController.toggleComplete(task);
    Get.find<DashboardController>().loadStats();
    Get.back();
  }

  Future<void> _deleteTask(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${task.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && task.id != null) {
      await taskController.removeTask(task.id!);
      Get.find<DashboardController>().loadStats();
      Get.back();
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isWarning;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final valueColor =
        isWarning ? colorScheme.error : colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: valueColor),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
