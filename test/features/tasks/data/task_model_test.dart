import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:agenda_academica/features/tasks/data/models/task_model.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';

import '../../../helpers/fakes.dart';

void main() {
  test('usa los campos en español que exigen las reglas de Firestore', () {
    final map = TaskModel.fromEntity(
      buildTask(status: TaskStatus.completed),
    ).toFirestore();

    expect(
      map.keys,
      unorderedEquals([
        'propietario',
        'titulo',
        'estado',
        'fechaLimite',
        'creadaEn',
        'actualizadaEn',
      ]),
    );
    expect(map['estado'], 'completa');
    expect(map['propietario'], 'uidA');
    expect(map['fechaLimite'], isA<Timestamp>());
  });

  test(
    'ida y vuelta conserva la tarea y marca la sincronización pendiente',
    () {
      final task = buildTask();
      final back = TaskModel.fromFirestore(
        task.id,
        TaskModel.fromEntity(task).toFirestore(),
        pendingSync: true,
      ).toEntity();

      expect(back.title, task.title);
      expect(back.status, TaskStatus.pending);
      expect(back.dueDate, task.dueDate);
      expect(back.pendingSync, isTrue);
    },
  );
}
