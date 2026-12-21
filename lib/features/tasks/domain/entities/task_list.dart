import 'package:equatable/equatable.dart';

import 'package:agenda_academica/features/tasks/domain/entities/task.dart';

/// Tareas del estudiante y si vienen de la caché del teléfono (sin servidor).
class TaskList extends Equatable {
  const TaskList({required this.tasks, required this.fromCache});

  final List<Task> tasks;
  final bool fromCache;

  int get pendingSyncCount => tasks.where((t) => t.pendingSync).length;

  @override
  List<Object?> get props => [tasks, fromCache];
}
