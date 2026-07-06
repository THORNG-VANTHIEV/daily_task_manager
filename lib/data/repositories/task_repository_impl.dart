import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDatasource _datasource;

  TaskRepositoryImpl(this._datasource);

  @override
  Future<List<TaskEntity>> getAllTasks() => _datasource.getAllTasks();

  @override
  Future<TaskEntity?> getTaskById(int id) => _datasource.getTaskById(id);

  @override
  Future<int> createTask(TaskEntity task) =>
      _datasource.createTask(TaskModel.fromEntity(task));

  @override
  Future<void> updateTask(TaskEntity task) =>
      _datasource.updateTask(TaskModel.fromEntity(task));

  @override
  Future<void> deleteTask(int id) => _datasource.deleteTask(id);

  @override
  Future<void> completeTask(int id, {required bool isCompleted}) =>
      _datasource.completeTask(id, isCompleted: isCompleted);
}
