import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class GetTaskById {
  final TaskRepository _repository;
  GetTaskById(this._repository);

  Future<TaskEntity?> call(int id) => _repository.getTaskById(id);
}
