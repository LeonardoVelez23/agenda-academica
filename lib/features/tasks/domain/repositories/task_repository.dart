import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task_list.dart';

abstract interface class TaskRepository {
  /// Tareas del estudiante, ordenadas por fecha límite. Emite un [Failure]
  /// como error del stream si el servidor niega el acceso.
  Stream<TaskList> watchTasks(String ownerId);

  /// Crea la tarea. Sin conexión queda guardada en el teléfono y se sincroniza
  /// al volver la red.
  Future<Result<Task>> create({
    required String ownerId,
    required String title,
    required DateTime dueDate,
  });

  Future<Result<void>> update(Task task);

  Future<Result<void>> delete(String taskId);
}
