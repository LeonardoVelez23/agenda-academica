import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_repository.dart';

class DeleteTaskUseCase {
  const DeleteTaskUseCase(this._repository);

  final TaskRepository _repository;

  Future<Result<void>> call(String taskId) => _repository.delete(taskId);
}
