import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:agenda_academica/features/tasks/domain/entities/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.now,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Task task;
  final DateTime now;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overdue = task.isOverdue(now);
    final date = DateFormat.yMMMEd('es').format(task.dueDate);
    final status = task.isCompleted
        ? 'Completa'
        : (overdue ? 'Vencida' : 'Pendiente');

    return Card(
      child: ListTile(
        onTap: onEdit,
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => onToggle(),
          semanticLabel: task.isCompleted
              ? 'Marcar «${task.title}» como pendiente'
              : 'Marcar «${task.title}» como completa',
        ),
        title: Text(
          task.title,
          style: task.isCompleted
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.onSurfaceVariant,
                )
              : null,
        ),
        subtitle: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Entrega: $date · $status',
              style: overdue ? TextStyle(color: theme.colorScheme.error) : null,
            ),
            if (task.pendingSync)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 16,
                    color: theme.colorScheme.tertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Sin sincronizar',
                    style: TextStyle(color: theme.colorScheme.tertiary),
                  ),
                ],
              ),
          ],
        ),
        trailing: IconButton(
          tooltip: 'Eliminar «${task.title}»',
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
