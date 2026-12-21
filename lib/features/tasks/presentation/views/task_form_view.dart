import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:agenda_academica/core/utils/validators.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/task_form_state.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/task_form_viewmodel.dart';
import 'package:agenda_academica/shared/viewmodels/connectivity_viewmodel.dart';
import 'package:agenda_academica/shared/widgets/offline_banner.dart';
import 'package:agenda_academica/shared/widgets/state_views.dart';

/// Formulario para crear o editar una tarea.
class TaskFormView extends StatefulWidget {
  const TaskFormView({super.key, required this.onDone});

  /// Se llama al guardar, con `offline` en `true` si quedó en el teléfono.
  final void Function({required bool offline}) onDone;

  @override
  State<TaskFormView> createState() => _TaskFormViewState();
}

class _TaskFormViewState extends State<TaskFormView> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TaskFormState state) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final initial = state.dueDate ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(today) ? today : initial,
      firstDate: initial.isBefore(today) ? initial : today,
      lastDate: today.add(const Duration(days: 365 * 2)),
      helpText: 'Fecha límite',
    );
    if (picked != null && mounted) {
      context.read<TaskFormViewModel>().dueDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<TaskFormViewModel>();
    final online = context.watch<ConnectivityViewModel>().state;
    return Scaffold(
      appBar: AppBar(
        title: Text(viewModel.isEditing ? 'Editar tarea' : 'Nueva tarea'),
      ),
      body: BlocConsumer<TaskFormViewModel, TaskFormState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: (context, state) {
          if (state.status == TaskFormStatus.editing &&
              _title.text != state.title) {
            _title.text = state.title;
          }
          if (state.status == TaskFormStatus.saved) {
            widget.onDone(
              offline: !context.read<ConnectivityViewModel>().state,
            );
          }
        },
        builder: (context, state) {
          if (state.status == TaskFormStatus.loading) {
            return const LoadingView();
          }
          final saving = state.status == TaskFormStatus.saving;
          final theme = Theme.of(context);
          return Column(
            children: [
              if (!online) const OfflineBanner(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (state.restoredDraft)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          'Recuperamos el borrador que no alcanzaste a guardar.',
                          style: TextStyle(color: theme.colorScheme.primary),
                        ),
                      ),
                    TextField(
                      key: const Key('task_title'),
                      controller: _title,
                      enabled: !saving,
                      maxLength: Validators.taskTitleMaxLength,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: viewModel.titleChanged,
                      decoration: InputDecoration(
                        labelText: 'Título *',
                        hintText: 'Ej.: Informe de laboratorio de física',
                        errorText: state.titleError,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Fecha límite *',
                        errorText: state.dueDateError,
                        border: const OutlineInputBorder(),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              state.dueDate == null
                                  ? 'Sin elegir'
                                  : DateFormat.yMMMMEEEEd(
                                      'es',
                                    ).format(state.dueDate!),
                            ),
                          ),
                          TextButton.icon(
                            key: const Key('task_pick_date'),
                            onPressed: saving ? null : () => _pickDate(state),
                            icon: const Icon(Icons.calendar_today),
                            label: const Text('Elegir'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '* Campo obligatorio',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (state.failure != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        state.failure!.message,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      key: const Key('task_save'),
                      onPressed: saving ? null : viewModel.submit,
                      icon: saving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: const Text('Guardar'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
