import 'package:flutter_test/flutter_test.dart';

import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/toggle_task_status_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/watch_tasks_usecase.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/tasks_state.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/tasks_viewmodel.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeTaskRepository repo;

  TasksViewModel build(String owner) => TasksViewModel(
    ownerId: owner,
    watchTasks: WatchTasksUseCase(repo),
    toggleStatus: ToggleTaskStatusUseCase(repo),
    deleteTask: DeleteTaskUseCase(repo),
  );

  setUp(() => repo = FakeTaskRepository());

  test('la cuenta B no ve las tareas de la cuenta A', () async {
    repo.stored
      ..add(buildTask(id: 'a1', ownerId: 'uidA'))
      ..add(buildTask(id: 'b1', ownerId: 'uidB'));
    final vm = build('uidB')..start();
    await pumpEventQueue();

    expect(vm.state.tasks.map((t) => t.id), ['b1']);
    await vm.close();
  });

  test('ordena pendientes por fecha y deja las completas al final', () async {
    repo.stored.addAll([
      buildTask(
        id: 'c',
        status: TaskStatus.completed,
        dueDate: DateTime(2026, 12, 1),
      ),
      buildTask(id: 'late', dueDate: DateTime(2026, 12, 30)),
      buildTask(id: 'soon', dueDate: DateTime(2026, 12, 21)),
    ]);
    final vm = build('uidA')..start();
    await pumpEventQueue();

    expect(vm.state.status, TasksStatus.ready);
    expect(vm.state.tasks.map((t) => t.id), ['soon', 'late', 'c']);
    await vm.close();
  });

  test('completar y eliminar se reflejan en la lista', () async {
    repo.stored.add(buildTask());
    final vm = build('uidA')..start();
    await pumpEventQueue();

    await vm.toggle(vm.state.tasks.single);
    await pumpEventQueue();
    expect(vm.state.tasks.single.isCompleted, isTrue);

    await vm.delete(vm.state.tasks.single);
    await pumpEventQueue();
    expect(vm.state.tasks, isEmpty);
    await vm.close();
  });

  test('si el servidor niega el acceso muestra el error', () async {
    repo.streamFailure = const PermissionFailure();
    final vm = build('uidA')..start();
    await pumpEventQueue();

    expect(vm.state.status, TasksStatus.failure);
    expect(vm.state.failure, const PermissionFailure());
    await vm.close();
  });

  test('un error al eliminar se informa sin perder la lista', () async {
    repo.stored.add(buildTask());
    final vm = build('uidA')..start();
    await pumpEventQueue();
    repo.nextFailure = const NetworkFailure();

    await vm.delete(vm.state.tasks.single);

    expect(vm.state.actionFailure, const NetworkFailure());
    expect(vm.state.tasks, hasLength(1));
    vm.actionFailureShown();
    expect(vm.state.actionFailure, isNull);
    await vm.close();
  });
}
