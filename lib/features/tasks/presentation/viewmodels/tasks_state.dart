import 'package:equatable/equatable.dart';

import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';

enum TasksStatus { loading, ready, failure }

class TasksState extends Equatable {
  const TasksState({
    this.status = TasksStatus.loading,
    this.tasks = const [],
    this.fromCache = false,
    this.failure,
    this.actionFailure,
  });

  final TasksStatus status;

  /// Pendientes primero (por fecha límite) y luego las completas.
  final List<Task> tasks;

  /// `true` si la lista viene de la caché del teléfono (sin servidor).
  final bool fromCache;

  /// Error al cargar la lista.
  final Failure? failure;

  /// Error de una acción (completar o eliminar); se muestra una vez.
  final Failure? actionFailure;

  int get pendingSyncCount => tasks.where((t) => t.pendingSync).length;

  TasksState copyWith({
    TasksStatus? status,
    List<Task>? tasks,
    bool? fromCache,
    Failure? failure,
    Failure? actionFailure,
  }) => TasksState(
    status: status ?? this.status,
    tasks: tasks ?? this.tasks,
    fromCache: fromCache ?? this.fromCache,
    failure: failure,
    actionFailure: actionFailure,
  );

  @override
  List<Object?> get props => [status, tasks, fromCache, failure, actionFailure];
}
