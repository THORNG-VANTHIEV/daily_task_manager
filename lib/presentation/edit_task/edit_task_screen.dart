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

class EditTaskScreen extends StatefulWidget {
  const EditTaskScreen({super.key});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  late TaskEntity _task;
  late TaskPriority _priority;
  String? _selectedCategory;
  DateTime? _dueDate;
  DateTime? _reminderTime;
  bool _isSaving = false;
  bool _initialized = false;

  CategoryController get _catController => Get.find<CategoryController>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final id = Get.arguments as int;
      final found = Get.find<TaskController>().getById(id);
      if (found == null) {
        Get.back();
        return;
      }
      _task = found;
      _titleController.text = _task.title;
      _descController.text = _task.description;
      _priority = _task.priority;
      _selectedCategory = _task.category;
      _dueDate = _task.dueDate;
      _reminderTime = _task.reminderTime;
      _catController.loadCategories();
    }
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
      appBar: AppBar(title: const Text('Edit Task')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppTextField(
              label: 'Title *',
              controller: _titleController,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Title is required';
                if (v.trim().length < AppConstants.taskTitleMinLength) {
                  return 'Title must be at least ${AppConstants.taskTitleMinLength} characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Description',
              controller: _descController,
              maxLines: 3,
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
              label: 'Save Changes',
              onPressed: _save,
              icon: Icons.save_rounded,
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
        initialValue: cats.contains(_selectedCategory) ? _selectedCategory : null,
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
    final updated = _task.copyWith(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _selectedCategory,
      priority: _priority,
      dueDate: _dueDate,
      clearDueDate: _dueDate == null,
      reminderTime: _reminderTime,
      clearReminderTime: _reminderTime == null,
      updatedAt: DateTime.now(),
    );
    await Get.find<TaskController>().editTask(updated);
    if (mounted) {
      setState(() => _isSaving = false);
      FocusScope.of(context).unfocus();
      Get.until((route) => route.settings.name == AppRoutes.home);
    }
  }
}
