import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:agenda_academica/features/tasks/domain/entities/task.dart';

/// Documento `tareas/{id}` de Firestore.
///
/// | Campo          | Tipo      | Propósito                         |
/// |----------------|-----------|-----------------------------------|
/// | (id documento) | string    | Identificador de la tarea         |
/// | propietario    | string    | uid del estudiante dueño          |
/// | titulo         | string    | Actividad pendiente (1–120)       |
/// | estado         | string    | `pendiente` o `completa`          |
/// | fechaLimite    | timestamp | Cuándo debe entregarse            |
/// | creadaEn       | timestamp | Fecha de creación                 |
/// | actualizadaEn  | timestamp | Último cambio                     |
class TaskModel {
  const TaskModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.status,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    this.pendingSync = false,
  });

  factory TaskModel.fromFirestore(
    String id,
    Map<String, dynamic> data, {
    bool pendingSync = false,
  }) => TaskModel(
    id: id,
    ownerId: data[fOwner] as String? ?? '',
    title: data[fTitle] as String? ?? '',
    status: data[fStatus] == statusCompleted
        ? TaskStatus.completed
        : TaskStatus.pending,
    dueDate: _date(data[fDueDate]),
    createdAt: _date(data[fCreatedAt]),
    updatedAt: _date(data[fUpdatedAt]),
    pendingSync: pendingSync,
  );

  factory TaskModel.fromEntity(Task task) => TaskModel(
    id: task.id,
    ownerId: task.ownerId,
    title: task.title,
    status: task.status,
    dueDate: task.dueDate,
    createdAt: task.createdAt,
    updatedAt: task.updatedAt,
    pendingSync: task.pendingSync,
  );

  static const collection = 'tareas';
  static const fOwner = 'propietario';
  static const fTitle = 'titulo';
  static const fStatus = 'estado';
  static const fDueDate = 'fechaLimite';
  static const fCreatedAt = 'creadaEn';
  static const fUpdatedAt = 'actualizadaEn';
  static const statusPending = 'pendiente';
  static const statusCompleted = 'completa';

  final String id;
  final String ownerId;
  final String title;
  final TaskStatus status;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool pendingSync;

  static DateTime _date(Object? value) => value is Timestamp
      ? value.toDate()
      : DateTime.fromMillisecondsSinceEpoch(0);

  Map<String, dynamic> toFirestore() => {
    fOwner: ownerId,
    fTitle: title,
    fStatus: status == TaskStatus.completed ? statusCompleted : statusPending,
    fDueDate: Timestamp.fromDate(dueDate),
    fCreatedAt: Timestamp.fromDate(createdAt),
    fUpdatedAt: Timestamp.fromDate(updatedAt),
  };

  Task toEntity() => Task(
    id: id,
    ownerId: ownerId,
    title: title,
    status: status,
    dueDate: dueDate,
    createdAt: createdAt,
    updatedAt: updatedAt,
    pendingSync: pendingSync,
  );
}
