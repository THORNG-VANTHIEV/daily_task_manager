import 'package:flutter/material.dart';

import '../../app/utils/date_formatter.dart';
import '../../domain/entities/task_entity.dart';
import 'priority_chip.dart';

/// Task list item card with completion toggle and actions.
class TaskCard extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onToggleComplete;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onToggleComplete,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isOverdue =
        !task.isCompleted && DateFormatter.isOverdue(task.dueDate);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Completion checkbox ──
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: _CompletionCheckbox(
                  isCompleted: task.isCompleted,
                  onChanged: onToggleComplete,
                  colorScheme: colorScheme,
                ),
              ),
              const SizedBox(width: 12),
              // ── Content ──
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: textTheme.titleMedium?.copyWith(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isCompleted
                                  ? colorScheme.onSurfaceVariant
                                  : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        PriorityChip(priority: task.priority, compact: true),
                      ],
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Category chip
                        _InfoChip(
                          icon: Icons.label_outline,
                          label: task.category,
                          colorScheme: colorScheme,
                        ),
                        if (task.dueDate != null) ...[
                          const SizedBox(width: 8),
                          _InfoChip(
                            icon: Icons.calendar_today_outlined,
                            label: DateFormatter.formatDate(task.dueDate),
                            colorScheme: colorScheme,
                            isWarning: isOverdue,
                          ),
                        ],
                        const Spacer(),
                        if (onDelete != null)
                          InkWell(
                            onTap: onDelete,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: colorScheme.error.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionCheckbox extends StatelessWidget {
  final bool isCompleted;
  final ValueChanged<bool>? onChanged;
  final ColorScheme colorScheme;

  const _CompletionCheckbox({
    required this.isCompleted,
    required this.onChanged,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!isCompleted),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: isCompleted ? colorScheme.primary : Colors.transparent,
          border: Border.all(
            color: isCompleted ? colorScheme.primary : colorScheme.outline,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: isCompleted
            ? Icon(Icons.check, size: 14, color: colorScheme.onPrimary)
            : null,
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final ColorScheme colorScheme;
  final bool isWarning;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.colorScheme,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isWarning ? colorScheme.error : colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: isWarning ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
