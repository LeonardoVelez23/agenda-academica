import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/core/utils/validators.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task_draft.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/task_draft_usecases.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/task_form_state.dart';

/// Crea una tarea nueva o edita [task]. Al crear, conserva un borrador en el
/// teléfono mientras se escribe.
class TaskFormViewModel extends Cubit<TaskFormState> {
  TaskFormViewModel({
    required this.ownerId,
    this.task,
    required this._createTask,
    required this._updateTask,
    required this._loadDraft,
    required this._saveDraft,
    required this._clearDraft,
  }) : super(const TaskFormState());

  final String ownerId;
  final Task? task;
  final CreateTaskUseCase _createTask;
  final UpdateTaskUseCase _updateTask;
  final LoadTaskDraftUseCase _loadDraft;
  final SaveTaskDraftUseCase _saveDraft;
  final ClearTaskDraftUseCase _clearDraft;

  bool get isEditing => task != null;

  Future<void> init() async {
    final existing = task;
    if (existing != null) {
      emit(
        TaskFormState(
          status: TaskFormStatus.editing,
          title: existing.title,
          dueDate: existing.dueDate,
        ),
      );
      return;
    }
    final draft = await _loadDraft(ownerId);
    if (isClosed) return;
    emit(
      TaskFormState(
        status: TaskFormStatus.editing,
        title: draft?.title ?? '',
        dueDate: draft?.dueDate,
        restoredDraft: draft != null && !draft.isEmpty,
      ),
    );
  }

  void titleChanged(String title) {
    emit(state.copyWith(title: title, dueDateError: state.dueDateError));
    _persistDraft();
  }

  void dueDateChanged(DateTime date) {
    emit(state.copyWith(dueDate: date, titleError: state.titleError));
    _persistDraft();
  }

  Future<void> submit() async {
    if (state.status == TaskFormStatus.saving) return;
    final titleError = Validators.taskTitle(state.title);
    final dateError = state.dueDate == null ? 'Elige la fecha límite.' : null;
    if (titleError != null || dateError != null) {
      emit(state.copyWith(titleError: titleError, dueDateError: dateError));
      return;
    }
    emit(state.copyWith(status: TaskFormStatus.saving));
    final existing = task;
    final Result<Object?> result = existing == null
        ? await _createTask(
            ownerId: ownerId,
            title: state.title,
            dueDate: state.dueDate,
          )
        : await _updateTask(
            existing,
            title: state.title,
            dueDate: state.dueDate,
          );
    if (isClosed) return;
    switch (result) {
      case Success():
        if (!isEditing) await _clearDraft(ownerId);
        if (!isClosed) emit(state.copyWith(status: TaskFormStatus.saved));
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: TaskFormStatus.editing,
            titleError: failure is ValidationFailure ? failure.message : null,
            failure: failure is ValidationFailure ? null : failure,
          ),
        );
    }
  }

  void _persistDraft() {
    if (isEditing) return;
    unawaited(
      _saveDraft(
        ownerId,
        TaskDraft(title: state.title, dueDate: state.dueDate),
      ),
    );
  }
}
