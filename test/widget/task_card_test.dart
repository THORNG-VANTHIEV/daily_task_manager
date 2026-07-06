import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daily_task_manager/domain/entities/task_entity.dart';
import 'package:daily_task_manager/domain/entities/task_priority.dart';
import 'package:daily_task_manager/shared/widgets/task_card.dart';

void main() {
  final testTask = TaskEntity(
    id: 1,
    title: 'Design the UI',
    description: 'Create wireframes and mockups',
    category: 'Work',
    priority: TaskPriority.high,
    isCompleted: false,
    createdAt: DateTime(2025, 7, 1),
    updatedAt: DateTime(2025, 7, 1),
  );

  Widget buildCard({
    TaskEntity? task,
    VoidCallback? onTap,
    ValueChanged<bool>? onToggle,
    VoidCallback? onDelete,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: TaskCard(
          task: task ?? testTask,
          onTap: onTap,
          onToggleComplete: onToggle,
          onDelete: onDelete,
        ),
      ),
    );
  }

  group('TaskCard', () {
    testWidgets('renders task title', (tester) async {
      await tester.pumpWidget(buildCard());
      expect(find.text('Design the UI'), findsOneWidget);
    });

    testWidgets('renders task description', (tester) async {
      await tester.pumpWidget(buildCard());
      expect(find.text('Create wireframes and mockups'), findsOneWidget);
    });

    testWidgets('renders category chip', (tester) async {
      await tester.pumpWidget(buildCard());
      expect(find.text('Work'), findsOneWidget);
    });

    testWidgets('renders priority chip', (tester) async {
      await tester.pumpWidget(buildCard());
      expect(find.text('High'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildCard(onTap: () => tapped = true));
      await tester.tap(find.byType(TaskCard));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('shows delete icon when onDelete provided', (tester) async {
      await tester.pumpWidget(buildCard(onDelete: () {}));
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('completed task has strikethrough title', (tester) async {
      final completedTask = testTask.copyWith(isCompleted: true);
      await tester.pumpWidget(buildCard(task: completedTask));
      final text = tester.widget<Text>(find.text('Design the UI'));
      expect(text.style?.decoration, TextDecoration.lineThrough);
    });
  });
}
