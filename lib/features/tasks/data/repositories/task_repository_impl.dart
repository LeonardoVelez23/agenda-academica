import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:agenda_academica/features/tasks/data/models/task_model.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task_list.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._remote, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final TaskRemoteDataSource _remote;
  final DateTime Function() _clock;

  @override
  Stream<TaskList> watchTasks(String ownerId) => _remote
      .watch(ownerId)
      .map(
        (s) => TaskList(
          tasks: [for (final m in s.tasks) m.toEntity()],
          fromCache: s.fromCache,
        ),
      )
      .handleError((Object e) => throw _failure(e), test: (e) => e is! Failure);

  @override
  Future<Result<Task>> create({
    required String ownerId,
    required String title,
    required DateTime dueDate,
  }) async {
    final now = _clock();
    final task = Task(
      id: _remote.newId(),
      ownerId: ownerId,
      title: title,
      status: TaskStatus.pending,
      dueDate: dueDate,
      createdAt: now,
      updatedAt: now,
      pendingSync: true,
    );
    return _guard(() async {
      await _remote.set(TaskModel.fromEntity(task));
      return task;
    });
  }

  @override
  Future<Result<void>> update(Task task) =>
      _guard(() => _remote.set(TaskModel.fromEntity(task)));

  @override
  Future<Result<void>> delete(String taskId) =>
      _guard(() => _remote.delete(taskId));

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Failed(_failure(e));
    }
  }

  static Failure _failure(Object error) {
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' => const PermissionFailure(),
        'unavailable' || 'deadline-exceeded' => const NetworkFailure(),
        _ => const UnexpectedFailure(),
      };
    }
    return const UnexpectedFailure();
  }
}
