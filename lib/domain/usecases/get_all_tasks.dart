import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class GetAllTasks {
  final TaskRepository _repository;
  GetAllTasks(this._repository);

  Future<List<TaskEntity>> call() => _repository.getAllTasks();
}
