import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_priority.dart';
import '../../app/constants/app_constants.dart';
import '../../app/utils/date_formatter.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../home/controllers/task_controller.dart';
import '../category/category_controller.dart';
import '../../app/routes/app_routes.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  late TaskPriority _priority;
  String? _selectedCategory;
  DateTime? _dueDate;
  DateTime? _reminderTime;
  bool _isSaving = false;

  CategoryController get _catController => Get.find<CategoryController>();

  @override
  void initState() {
    super.initState();
    _priority = TaskPriority.medium;
    _catController.loadCategories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Task'),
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
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppTextField(
              label: 'Title *',
              hint: 'Enter task title',
              controller: _titleController,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Title is required';
                if (v.trim().length < AppConstants.taskTitleMinLength) {
                  return 'Title must be at least ${AppConstants.taskTitleMinLength} characters';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Description',
              hint: 'Enter task description (optional)',
              controller: _descController,
              maxLines: 3,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 20),
            _buildCategoryDropdown(),
            const SizedBox(height: 16),
            _buildPrioritySelector(),
            const SizedBox(height: 16),
            _buildDateTimePicker(
              label: 'Due Date',
              value: _dueDate,
              icon: Icons.calendar_today_outlined,
              onPick: _pickDueDate,
              onClear: () => setState(() => _dueDate = null),
            ),
            const SizedBox(height: 16),
            _buildDateTimePicker(
              label: 'Reminder',
              value: _reminderTime,
              icon: Icons.notifications_outlined,
              onPick: _pickReminderTime,
              onClear: () => setState(() => _reminderTime = null),
            ),
            const SizedBox(height: 32),
            AppButton(
              label: 'Create Task',
              onPressed: _save,
              icon: Icons.add_task_rounded,
              isLoading: _isSaving,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Obx(() {
      final cats = _catController.categoryNames;
      return DropdownButtonFormField<String>(
        initialValue: _selectedCategory,
        decoration: const InputDecoration(
          labelText: 'Category *',
          prefixIcon: Icon(Icons.label_outline),
        ),
        items: cats.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (v) => setState(() => _selectedCategory = v),
        validator: (v) => v == null ? 'Category is required' : null,
      );
    });
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Priority *',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
        const SizedBox(height: 8),
        Row(
          children: TaskPriority.values.map((p) {
            final selected = _priority == p;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(p.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _priority = p),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateTimePicker({
    required String label,
    required DateTime? value,
    required IconData icon,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    return AppTextField(
      label: label,
      controller: TextEditingController(
        text: value != null ? DateFormatter.formatDateTime(value) : '',
      ),
      readOnly: true,
      prefixIcon: Icon(icon),
      suffixIcon: value != null
          ? IconButton(icon: const Icon(Icons.clear), onPressed: onClear)
          : const Icon(Icons.chevron_right),
      onTap: onPick,
    );
  }

  Future<void> _pickDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (date != null && mounted) setState(() => _dueDate = date);
  }

  Future<void> _pickReminderTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _reminderTime ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_reminderTime ?? DateTime.now()),
    );
    if (time == null || !mounted) return;
    setState(() {
      _reminderTime = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final task = TaskEntity(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _selectedCategory!,
      priority: _priority,
      dueDate: _dueDate,
      reminderTime: _reminderTime,
      isCompleted: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await Get.find<TaskController>().addTask(task);
    if (mounted) {
      setState(() => _isSaving = false);
      FocusScope.of(context).unfocus();
      Get.until((route) => route.settings.name == AppRoutes.home);
    }
  }
}
