import 'package:equatable/equatable.dart';

import 'package:agenda_academica/core/errors/failure.dart';

enum TaskFormStatus { loading, editing, saving, saved }

class TaskFormState extends Equatable {
  const TaskFormState({
    this.status = TaskFormStatus.loading,
    this.title = '',
    this.dueDate,
    this.titleError,
    this.dueDateError,
    this.failure,
    this.restoredDraft = false,
  });

  final TaskFormStatus status;
  final String title;
  final DateTime? dueDate;
  final String? titleError;
  final String? dueDateError;
  final Failure? failure;

  /// `true` si el formulario se llenó con un borrador guardado.
  final bool restoredDraft;

  TaskFormState copyWith({
    TaskFormStatus? status,
    String? title,
    DateTime? dueDate,
    String? titleError,
    String? dueDateError,
    Failure? failure,
    bool? restoredDraft,
  }) => TaskFormState(
    status: status ?? this.status,
    title: title ?? this.title,
    dueDate: dueDate ?? this.dueDate,
    titleError: titleError,
    dueDateError: dueDateError,
    failure: failure,
    restoredDraft: restoredDraft ?? this.restoredDraft,
  );

  @override
  List<Object?> get props => [
    status,
    title,
    dueDate,
    titleError,
    dueDateError,
    failure,
    restoredDraft,
  ];
}
