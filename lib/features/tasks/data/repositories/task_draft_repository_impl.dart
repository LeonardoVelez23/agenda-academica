import 'package:agenda_academica/features/tasks/data/datasources/task_draft_local_datasource.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task_draft.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_draft_repository.dart';

class TaskDraftRepositoryImpl implements TaskDraftRepository {
  TaskDraftRepositoryImpl(this._local);

  final TaskDraftLocalDataSource _local;

  @override
  Future<TaskDraft?> load(String ownerId) async {
    final json = await _local.read(ownerId);
    if (json == null) return null;
    final due = json['dueDate'] as String?;
    return TaskDraft(
      title: json['title'] as String? ?? '',
      dueDate: due == null ? null : DateTime.tryParse(due),
    );
  }

  @override
  Future<void> save(String ownerId, TaskDraft draft) => _local.write(ownerId, {
    'title': draft.title,
    'dueDate': draft.dueDate?.toIso8601String(),
  });

  @override
  Future<void> clear(String ownerId) => _local.remove(ownerId);
}
