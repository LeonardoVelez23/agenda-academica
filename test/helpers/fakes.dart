import 'dart:async';

import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/network/connectivity_monitor.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/auth/domain/entities/app_user.dart';
import 'package:agenda_academica/features/auth/domain/repositories/auth_repository.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task_draft.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task_list.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_draft_repository.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_repository.dart';

final fixedNow = DateTime(2026, 12, 20, 10);

Task buildTask({
  String id = 't1',
  String ownerId = 'uidA',
  String title = 'Informe de física',
  TaskStatus status = TaskStatus.pending,
  DateTime? dueDate,
  bool pendingSync = false,
}) => Task(
  id: id,
  ownerId: ownerId,
  title: title,
  status: status,
  dueDate: dueDate ?? DateTime(2026, 12, 22),
  createdAt: fixedNow,
  updatedAt: fixedNow,
  pendingSync: pendingSync,
);

/// Repositorio en memoria que, como las reglas de Firestore, solo deja ver y
/// tocar las tareas del propietario.
class FakeTaskRepository implements TaskRepository {
  final List<Task> stored = [];
  final _changes = StreamController<void>.broadcast();
  Failure? nextFailure;
  Failure? streamFailure;
  bool fromCache = false;
  int _ids = 0;

  void _notify() => _changes.add(null);

  @override
  Stream<TaskList> watchTasks(String ownerId) async* {
    if (streamFailure != null) throw streamFailure!;
    TaskList snapshot() => TaskList(
      tasks: stored.where((t) => t.ownerId == ownerId).toList(),
      fromCache: fromCache,
    );
    yield snapshot();
    await for (final _ in _changes.stream) {
      yield snapshot();
    }
  }

  @override
  Future<Result<Task>> create({
    required String ownerId,
    required String title,
    required DateTime dueDate,
  }) async {
    if (nextFailure case final f?) return Failed(f);
    final task = buildTask(
      id: 'n${_ids++}',
      ownerId: ownerId,
      title: title,
      dueDate: dueDate,
      pendingSync: fromCache,
    );
    stored.add(task);
    _notify();
    return Success(task);
  }

  @override
  Future<Result<void>> update(Task task) async {
    if (nextFailure case final f?) return Failed(f);
    final i = stored.indexWhere((t) => t.id == task.id);
    if (i < 0 || stored[i].ownerId != task.ownerId) {
      return const Failed(PermissionFailure());
    }
    stored[i] = task;
    _notify();
    return const Success(null);
  }

  @override
  Future<Result<void>> delete(String taskId) async {
    if (nextFailure case final f?) return Failed(f);
    stored.removeWhere((t) => t.id == taskId);
    _notify();
    return const Success(null);
  }
}

class FakeDraftRepository implements TaskDraftRepository {
  final Map<String, TaskDraft> drafts = {};

  @override
  Future<TaskDraft?> load(String ownerId) async => drafts[ownerId];

  @override
  Future<void> save(String ownerId, TaskDraft draft) async =>
      drafts[ownerId] = draft;

  @override
  Future<void> clear(String ownerId) async => drafts.remove(ownerId);
}

class FakeAuthRepository implements AuthRepository {
  final _users = StreamController<AppUser?>.broadcast();
  Result<AppUser> nextResult = const Success(
    AppUser(id: 'uidA', email: 'estudiante.a@agenda.test'),
  );
  int signInCalls = 0;

  @override
  Stream<AppUser?> get userChanges => _users.stream;

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    return nextResult;
  }

  @override
  Future<void> signOut() async => _users.add(null);
}

class FakeConnectivityMonitor implements ConnectivityMonitor {
  FakeConnectivityMonitor({this.online = true});

  bool online;
  final _changes = StreamController<bool>.broadcast();

  void set(bool value) {
    online = value;
    _changes.add(value);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onlineChanges => _changes.stream;
}
