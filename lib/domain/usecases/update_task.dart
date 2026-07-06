import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class UpdateTask {
  final TaskRepository _repository;
  UpdateTask(this._repository);

  Future<void> call(TaskEntity task) => _repository.updateTask(task);
}
