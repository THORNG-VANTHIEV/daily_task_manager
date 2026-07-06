import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:daily_task_manager/domain/entities/task_entity.dart';
import 'package:daily_task_manager/domain/entities/task_priority.dart';
import 'package:daily_task_manager/domain/repositories/task_repository.dart';
import 'package:daily_task_manager/domain/usecases/get_all_tasks.dart';
import 'package:daily_task_manager/domain/usecases/create_task.dart';
import 'package:daily_task_manager/domain/usecases/delete_task.dart';
import 'package:daily_task_manager/domain/usecases/complete_task.dart';

// Manual mock — no code generation required
class MockTaskRepository extends Mock implements TaskRepository {
  @override
  Future<List<TaskEntity>> getAllTasks() =>
      super.noSuchMethod(
        Invocation.method(#getAllTasks, []),
        returnValue: Future.value(<TaskEntity>[]),
      );

  @override
  Future<TaskEntity?> getTaskById(int id) =>
      super.noSuchMethod(
        Invocation.method(#getTaskById, [id]),
        returnValue: Future.value(null),
      );

  @override
  Future<int> createTask(TaskEntity task) =>
      super.noSuchMethod(
        Invocation.method(#createTask, [task]),
        returnValue: Future.value(0),
      );

  @override
  Future<void> updateTask(TaskEntity task) =>
      super.noSuchMethod(
        Invocation.method(#updateTask, [task]),
        returnValue: Future<void>.value(),
      );

  @override
  Future<void> deleteTask(int id) =>
      super.noSuchMethod(
        Invocation.method(#deleteTask, [id]),
        returnValue: Future<void>.value(),
      );

  @override
  Future<void> completeTask(int id, {required bool isCompleted}) =>
      super.noSuchMethod(
        Invocation.method(#completeTask, [id], {#isCompleted: isCompleted}),
        returnValue: Future<void>.value(),
      );
}

void main() {
  late MockTaskRepository mockRepo;
  late GetAllTasks getAllTasks;
  late CreateTask createTask;
  late DeleteTask deleteTask;
  late CompleteTask completeTask;

  final testTask = TaskEntity(
    id: 1,
    title: 'Buy groceries',
    description: 'Milk, eggs, bread',
    category: 'Personal',
    priority: TaskPriority.medium,
    isCompleted: false,
    createdAt: DateTime(2025, 7, 1),
    updatedAt: DateTime(2025, 7, 1),
  );

  setUp(() {
    mockRepo = MockTaskRepository();
    getAllTasks = GetAllTasks(mockRepo);
    createTask = CreateTask(mockRepo);
    deleteTask = DeleteTask(mockRepo);
    completeTask = CompleteTask(mockRepo);
  });

  group('GetAllTasks', () {
    test('returns list of tasks from repository', () async {
      when(mockRepo.getAllTasks()).thenAnswer((_) async => [testTask]);

      final result = await getAllTasks();

      expect(result, [testTask]);
      verify(mockRepo.getAllTasks()).called(1);
    });

    test('returns empty list when no tasks', () async {
      when(mockRepo.getAllTasks()).thenAnswer((_) async => []);

      final result = await getAllTasks();

      expect(result, isEmpty);
    });
  });

  group('CreateTask', () {
    test('creates task and returns id', () async {
      when(mockRepo.createTask(testTask)).thenAnswer((_) async => 42);

      final id = await createTask(testTask);

      expect(id, 42);
      verify(mockRepo.createTask(testTask)).called(1);
    });
  });

  group('DeleteTask', () {
    test('deletes task by id', () async {
      when(mockRepo.deleteTask(1)).thenAnswer((_) async {});

      await deleteTask(1);

      verify(mockRepo.deleteTask(1)).called(1);
    });
  });

  group('CompleteTask', () {
    test('marks task as complete', () async {
      when(mockRepo.completeTask(1, isCompleted: true))
          .thenAnswer((_) async {});

      await completeTask(1, isCompleted: true);

      verify(mockRepo.completeTask(1, isCompleted: true)).called(1);
    });

    test('restores task to pending', () async {
      when(mockRepo.completeTask(1, isCompleted: false))
          .thenAnswer((_) async {});

      await completeTask(1, isCompleted: false);

      verify(mockRepo.completeTask(1, isCompleted: false)).called(1);
    });
  });
}
