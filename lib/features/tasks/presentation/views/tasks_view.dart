import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/tasks_state.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/tasks_viewmodel.dart';
import 'package:agenda_academica/features/tasks/presentation/widgets/task_tile.dart';
import 'package:agenda_academica/shared/viewmodels/connectivity_viewmodel.dart';
import 'package:agenda_academica/shared/widgets/offline_banner.dart';
import 'package:agenda_academica/shared/widgets/state_views.dart';

/// Listado de tareas del estudiante con sesión.
class TasksView extends StatelessWidget {
  const TasksView({
    super.key,
    required this.userEmail,
    required this.onCreate,
    required this.onEdit,
    required this.onSignOut,
  });

  final String userEmail;
  final VoidCallback onCreate;
  final ValueChanged<Task> onEdit;
  final VoidCallback onSignOut;

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar tarea?'),
        content: Text('Se eliminará «${task.title}». No se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirm_delete'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<TasksViewModel>().delete(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityViewModel>().state;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mis tareas'),
            Text(userEmail, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: onSignOut,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onCreate,
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
      body: BlocConsumer<TasksViewModel, TasksState>(
        listenWhen: (a, b) =>
            b.actionFailure != null && a.actionFailure != b.actionFailure,
        listener: (context, state) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.actionFailure!.message)));
          context.read<TasksViewModel>().actionFailureShown();
        },
        builder: (context, state) => Column(
          children: [
            if (!online) OfflineBanner(pendingCount: state.pendingSyncCount),
            Expanded(child: _content(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, TasksState state) {
    switch (state.status) {
      case TasksStatus.loading:
        return const LoadingView(message: 'Cargando tus tareas…');
      case TasksStatus.failure:
        return MessageView(
          icon: Icons.error_outline,
          title: 'No se pudieron cargar tus tareas',
          message: state.failure?.message,
          actionLabel: 'Reintentar',
          onAction: context.read<TasksViewModel>().start,
        );
      case TasksStatus.ready when state.tasks.isEmpty:
        return MessageView(
          icon: Icons.inbox_outlined,
          title: 'Aún no tienes tareas',
          message: 'Crea la primera con «Nueva tarea».',
          actionLabel: 'Nueva tarea',
          onAction: onCreate,
        );
      case TasksStatus.ready:
        final now = DateTime.now();
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
          itemCount: state.tasks.length,
          itemBuilder: (context, i) {
            final task = state.tasks[i];
            return TaskTile(
              key: ValueKey(task.id),
              task: task,
              now: now,
              onToggle: () => context.read<TasksViewModel>().toggle(task),
              onEdit: () => onEdit(task),
              onDelete: () => _confirmDelete(context, task),
            );
          },
        );
    }
  }
}
