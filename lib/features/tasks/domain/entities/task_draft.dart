import 'package:equatable/equatable.dart';

/// Borrador del formulario: se conserva si se pierde la conexión o se cierra la app.
class TaskDraft extends Equatable {
  const TaskDraft({required this.title, this.dueDate});

  final String title;
  final DateTime? dueDate;

  bool get isEmpty => title.trim().isEmpty && dueDate == null;

  @override
  List<Object?> get props => [title, dueDate];
}
