import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/core/utils/validators.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_repository.dart';

/// Edita el título y la fecha límite de una tarea.
class UpdateTaskUseCase {
  const UpdateTaskUseCase(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final TaskRepository _repository;
  final DateTime Function() _clock;

  Future<Result<void>> call(
    Task task, {
    required String title,
    required DateTime? dueDate,
  }) async {
    final error = Validators.taskTitle(title);
    if (error != null) return Failed(ValidationFailure(error));
    if (dueDate == null) {
      return const Failed(ValidationFailure('Elige la fecha límite.'));
    }
    return _repository.update(
      task.copyWith(title: title.trim(), dueDate: dueDate, updatedAt: _clock()),
    );
  }
}
