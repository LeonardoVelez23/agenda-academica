import 'package:agenda_academica/features/tasks/domain/entities/task_draft.dart';

abstract interface class TaskDraftRepository {
  Future<TaskDraft?> load(String ownerId);
  Future<void> save(String ownerId, TaskDraft draft);
  Future<void> clear(String ownerId);
}
