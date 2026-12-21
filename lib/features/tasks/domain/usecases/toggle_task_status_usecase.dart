import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_repository.dart';

/// Marca la tarea como completa (o la devuelve a pendiente).
class ToggleTaskStatusUseCase {
  const ToggleTaskStatusUseCase(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final TaskRepository _repository;
  final DateTime Function() _clock;

  Future<Result<void>> call(Task task) => _repository.update(
    task.copyWith(
      status: task.isCompleted ? TaskStatus.pending : TaskStatus.completed,
      updatedAt: _clock(),
    ),
  );
}
