import 'package:agenda_academica/features/tasks/domain/entities/task_draft.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_draft_repository.dart';

class LoadTaskDraftUseCase {
  const LoadTaskDraftUseCase(this._repository);
  final TaskDraftRepository _repository;

  Future<TaskDraft?> call(String ownerId) => _repository.load(ownerId);
}

class SaveTaskDraftUseCase {
  const SaveTaskDraftUseCase(this._repository);
  final TaskDraftRepository _repository;

  Future<void> call(String ownerId, TaskDraft draft) => draft.isEmpty
      ? _repository.clear(ownerId)
      : _repository.save(ownerId, draft);
}

class ClearTaskDraftUseCase {
  const ClearTaskDraftUseCase(this._repository);
  final TaskDraftRepository _repository;

  Future<void> call(String ownerId) => _repository.clear(ownerId);
}
