import 'package:agenda_academica/features/tasks/domain/entities/task_list.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_repository.dart';

class WatchTasksUseCase {
  const WatchTasksUseCase(this._repository);

  final TaskRepository _repository;

  Stream<TaskList> call(String ownerId) => _repository.watchTasks(ownerId);
}
