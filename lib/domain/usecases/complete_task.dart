import '../repositories/task_repository.dart';

class CompleteTask {
  final TaskRepository _repository;
  CompleteTask(this._repository);

  Future<void> call(int id, {required bool isCompleted}) =>
      _repository.completeTask(id, isCompleted: isCompleted);
}
