import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/task_controller.dart';
import '../../../domain/entities/task_priority.dart';
import '../../../shared/widgets/task_card.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../app/routes/app_routes.dart';
import '../../../presentation/home/controllers/dashboard_controller.dart';

class TaskListView extends StatefulWidget {
  final TaskController controller;

  const TaskListView({super.key, required this.controller});

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchBar(context),
        _buildFilterBar(context),
        Expanded(child: _buildList(context)),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: SearchBar(
        controller: _searchController,
        hintText: 'Search tasks…',
        leading: const Icon(Icons.search_rounded),
        trailing: [
          Obx(() => widget.controller.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    widget.controller.setSearch('');
                  },
                )
              : const SizedBox.shrink()),
        ],
        onChanged: widget.controller.setSearch,
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    return Obx(() {
      final tc = widget.controller;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // Status filter
            _FilterChip(
              label: 'All',
              selected: tc.filterStatus.value == FilterStatus.all,
              onSelected: (_) => tc.setFilterStatus(FilterStatus.all),
            ),
            const SizedBox(width: 6),
            _FilterChip(
              label: 'Pending',
              selected: tc.filterStatus.value == FilterStatus.pending,
              onSelected: (_) => tc.setFilterStatus(FilterStatus.pending),
            ),
            const SizedBox(width: 6),
            _FilterChip(
              label: 'Completed',
              selected: tc.filterStatus.value == FilterStatus.completed,
              onSelected: (_) => tc.setFilterStatus(FilterStatus.completed),
            ),
            const SizedBox(width: 12),
            // Priority filter
            _buildPriorityFilter(context),
            const SizedBox(width: 12),
            // Sort
            _buildSortMenu(context),
            if (_hasActiveFilters()) ...[
              const SizedBox(width: 12),
              ActionChip(
                label: const Text('Clear'),
                avatar: const Icon(Icons.filter_alt_off_outlined, size: 16),
                onPressed: () {
                  _searchController.clear();
                  tc.clearFilters();
                },
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildPriorityFilter(BuildContext context) {
    return Obx(() => PopupMenuButton<TaskPriority?>(
          onSelected: widget.controller.setFilterPriority,
          itemBuilder: (_) => [
            const PopupMenuItem(value: null, child: Text('All Priorities')),
            ...TaskPriority.values.map(
              (p) => PopupMenuItem(value: p, child: Text(p.label)),
            ),
          ],
          child: Chip(
            avatar: const Icon(Icons.flag_outlined, size: 16),
            label: Text(
              widget.controller.filterPriority.value?.label ?? 'Priority',
            ),
          ),
        ));
  }

  Widget _buildSortMenu(BuildContext context) {
    const labels = {
      SortBy.createdDate: 'Newest',
      SortBy.dueDate: 'Due Date',
      SortBy.priority: 'Priority',
    };
    return Obx(() => PopupMenuButton<SortBy>(
          onSelected: widget.controller.setSortBy,
          itemBuilder: (_) => SortBy.values
              .map((s) =>
                  PopupMenuItem(value: s, child: Text(labels[s] ?? s.name)))
              .toList(),
          child: Chip(
            avatar: const Icon(Icons.sort_rounded, size: 16),
            label: Text(labels[widget.controller.sortBy.value] ?? 'Sort'),
          ),
        ));
  }

  bool _hasActiveFilters() {
    final tc = widget.controller;
    return tc.searchQuery.value.isNotEmpty ||
        tc.filterStatus.value != FilterStatus.all ||
        tc.filterPriority.value != null ||
        tc.filterCategory.value.isNotEmpty;
  }

  Widget _buildList(BuildContext context) {
    return Obx(() {
      if (widget.controller.isLoading.value) return const LoadingWidget();
      final tasks = widget.controller.filteredTasks;
      if (tasks.isEmpty) {
        return const EmptyStateWidget(
          icon: Icons.task_alt_outlined,
          title: 'No tasks found',
          subtitle: 'Add a new task using the + button below.',
        );
      }
      return RefreshIndicator(
        onRefresh: () async {
          await widget.controller.loadTasks();
          Get.find<DashboardController>().loadStats();
        },
        child: ListView.builder(
          padding: const EdgeInsets.only(bottom: 100),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return TaskCard(
              key: ValueKey(task.id),
              task: task,
              onTap: () async {
                await Get.toNamed(AppRoutes.taskDetail, arguments: task.id);
                widget.controller.loadTasks();
                Get.find<DashboardController>().loadStats();
              },
              onToggleComplete: (_) => widget.controller.toggleComplete(task),
              onDelete: () async {
                final confirmed = await _confirmDelete(context, task.title);
                if (confirmed && task.id != null) {
                  widget.controller.removeTask(task.id!);
                  Get.find<DashboardController>().loadStats();
                }
              },
            );
          },
        ),
      );
    });
  }

  Future<bool> _confirmDelete(BuildContext context, String title) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Task'),
            content: Text('Delete "$title"? This action cannot be undone.'),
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
        ) ??
        false;
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
    );
  }
}
