import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class CreateTask {
  final TaskRepository _repository;
  CreateTask(this._repository);

  Future<int> call(TaskEntity task) => _repository.createTask(task);
}
