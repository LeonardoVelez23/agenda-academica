import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:agenda_academica/features/tasks/data/models/task_model.dart';

/// Única clase que habla con Cloud Firestore.
///
/// Firestore guarda cada escritura primero en la caché del teléfono y la envía
/// al servidor cuando hay red. El `Future` de una escritura solo termina cuando
/// el servidor la confirma, así que se espera como máximo [ackWindow]: si el
/// servidor la rechaza en ese tiempo se informa; si no responde (modo avión),
/// la escritura queda en cola y se sincroniza sola al volver la conexión.
class TaskRemoteDataSource {
  TaskRemoteDataSource(
    this._firestore, {
    this.ackWindow = const Duration(milliseconds: 1500),
  });

  final FirebaseFirestore _firestore;
  final Duration ackWindow;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection(TaskModel.collection);

  String newId() => _tasks.doc().id;

  /// La consulta filtra por propietario: las reglas de seguridad rechazan
  /// cualquier consulta que pueda devolver tareas de otro estudiante.
  Stream<({List<TaskModel> tasks, bool fromCache})> watch(String ownerId) =>
      _tasks
          .where(TaskModel.fOwner, isEqualTo: ownerId)
          .orderBy(TaskModel.fDueDate)
          .snapshots(includeMetadataChanges: true)
          .map(
            (snapshot) => (
              tasks: [
                for (final doc in snapshot.docs)
                  TaskModel.fromFirestore(
                    doc.id,
                    doc.data(),
                    pendingSync: doc.metadata.hasPendingWrites,
                  ),
              ],
              fromCache: snapshot.metadata.isFromCache,
            ),
          );

  Future<void> set(TaskModel task) =>
      _awaitAck(_tasks.doc(task.id).set(task.toFirestore()));

  Future<void> delete(String id) => _awaitAck(_tasks.doc(id).delete());

  Future<void> _awaitAck(Future<void> write) async {
    try {
      await write.timeout(ackWindow);
    } on TimeoutException {
      unawaited(
        write.catchError(
          (Object e) => debugPrint('Escritura rechazada al sincronizar: $e'),
        ),
      );
    }
  }
}
