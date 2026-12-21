import 'package:equatable/equatable.dart';

enum TaskStatus { pending, completed }

/// Tarea académica de un estudiante.
class Task extends Equatable {
  const Task({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.status,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    this.pendingSync = false,
  });

  /// Identificador: distingue cada tarea.
  final String id;

  /// Propietario: uid del estudiante dueño de la tarea.
  final String ownerId;
  final String title;
  final TaskStatus status;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// `true` mientras el cambio solo está en el teléfono (sin confirmar en la nube).
  final bool pendingSync;

  bool get isCompleted => status == TaskStatus.completed;

  bool isOverdue(DateTime now) =>
      !isCompleted &&
      DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
      ).isBefore(DateTime(now.year, now.month, now.day));

  Task copyWith({
    String? title,
    TaskStatus? status,
    DateTime? dueDate,
    DateTime? updatedAt,
  }) => Task(
    id: id,
    ownerId: ownerId,
    title: title ?? this.title,
    status: status ?? this.status,
    dueDate: dueDate ?? this.dueDate,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    pendingSync: pendingSync,
  );

  @override
  List<Object?> get props => [
    id,
    ownerId,
    title,
    status,
    dueDate,
    createdAt,
    updatedAt,
    pendingSync,
  ];
}
