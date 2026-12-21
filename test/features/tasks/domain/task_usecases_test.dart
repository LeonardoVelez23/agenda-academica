import 'package:flutter_test/flutter_test.dart';

import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/toggle_task_status_usecase.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeTaskRepository repo;

  setUp(() => repo = FakeTaskRepository());

  group('CreateTaskUseCase', () {
    test('rechaza el título vacío sin llegar al repositorio', () async {
      final result = await CreateTaskUseCase(repo)(
        ownerId: 'uidA',
        title: '  ',
        dueDate: DateTime(2026, 12, 22),
      );

      expect(result, isA<Failed<Task>>());
      expect(
        (result as Failed).failure,
        const ValidationFailure('El título no puede estar vacío.'),
      );
      expect(repo.stored, isEmpty);
    });

    test('exige la fecha límite', () async {
      final result = await CreateTaskUseCase(repo)(
        ownerId: 'uidA',
        title: 'Ensayo',
        dueDate: null,
      );
      expect(result, isA<Failed<Task>>());
    });

    test('guarda con el título sin espacios sobrantes', () async {
      final result = await CreateTaskUseCase(repo)(
        ownerId: 'uidA',
        title: '  Ensayo  ',
        dueDate: DateTime(2026, 12, 22),
      );

      expect(result, isA<Success<Task>>());
      expect(repo.stored.single.title, 'Ensayo');
      expect(repo.stored.single.status, TaskStatus.pending);
    });
  });

  test('ToggleTaskStatusUseCase marca completa y vuelve a pendiente', () async {
    repo.stored.add(buildTask());
    final toggle = ToggleTaskStatusUseCase(repo, clock: () => fixedNow);

    await toggle(repo.stored.single);
    expect(repo.stored.single.status, TaskStatus.completed);

    await toggle(repo.stored.single);
    expect(repo.stored.single.status, TaskStatus.pending);
  });

  test('la cuenta B no puede modificar una tarea de la cuenta A', () async {
    repo.stored.add(buildTask(ownerId: 'uidA'));
    final ajena = buildTask(ownerId: 'uidB');

    final result = await ToggleTaskStatusUseCase(repo)(ajena);

    expect((result as Failed).failure, isA<PermissionFailure>());
    expect(repo.stored.single.status, TaskStatus.pending);
  });
}
