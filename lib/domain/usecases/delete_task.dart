import '../repositories/task_repository.dart';

class DeleteTask {
  final TaskRepository _repository;
  DeleteTask(this._repository);

  Future<void> call(int id) => _repository.deleteTask(id);
}
