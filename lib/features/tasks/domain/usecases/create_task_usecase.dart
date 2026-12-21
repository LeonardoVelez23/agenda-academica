import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/core/utils/validators.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_repository.dart';

class CreateTaskUseCase {
  const CreateTaskUseCase(this._repository);

  final TaskRepository _repository;

  Future<Result<Task>> call({
    required String ownerId,
    required String title,
    required DateTime? dueDate,
  }) async {
    final error = Validators.taskTitle(title);
    if (error != null) return Failed(ValidationFailure(error));
    if (dueDate == null) {
      return const Failed(ValidationFailure('Elige la fecha límite.'));
    }
    return _repository.create(
      ownerId: ownerId,
      title: title.trim(),
      dueDate: dueDate,
    );
  }
}
