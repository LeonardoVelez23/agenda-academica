import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task_list.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/toggle_task_status_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/watch_tasks_usecase.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/tasks_state.dart';

class TasksViewModel extends Cubit<TasksState> {
  TasksViewModel({
    required this.ownerId,
    required this._watchTasks,
    required this._toggleStatus,
    required this._deleteTask,
  }) : super(const TasksState());

  final String ownerId;
  final WatchTasksUseCase _watchTasks;
  final ToggleTaskStatusUseCase _toggleStatus;
  final DeleteTaskUseCase _deleteTask;
  StreamSubscription<TaskList>? _subscription;

  /// Escucha las tareas en tiempo real (también sin conexión, desde la caché).
  void start() {
    _subscription?.cancel();
    emit(const TasksState());
    _subscription = _watchTasks(ownerId).listen(
      (list) => emit(
        state.copyWith(
          status: TasksStatus.ready,
          tasks: _sorted(list.tasks),
          fromCache: list.fromCache,
          actionFailure: state.actionFailure,
        ),
      ),
      onError: (Object e) => emit(
        state.copyWith(
          status: TasksStatus.failure,
          failure: e is Failure ? e : const UnexpectedFailure(),
        ),
      ),
    );
  }

  Future<void> toggle(Task task) async => _report(await _toggleStatus(task));

  Future<void> delete(Task task) async => _report(await _deleteTask(task.id));

  void actionFailureShown() => emit(state.copyWith(failure: state.failure));

  void _report(Result<void> result) {
    if (result case Failed(:final failure) when !isClosed) {
      emit(state.copyWith(failure: state.failure, actionFailure: failure));
    }
  }

  static List<Task> _sorted(List<Task> tasks) {
    int byDate(Task a, Task b) => a.dueDate.compareTo(b.dueDate);
    return [
      ...tasks.where((t) => !t.isCompleted).toList()..sort(byDate),
      ...tasks.where((t) => t.isCompleted).toList()..sort(byDate),
    ];
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
