import 'package:flutter_test/flutter_test.dart';

import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task_draft.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/task_draft_usecases.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/task_form_state.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/task_form_viewmodel.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeTaskRepository repo;
  late FakeDraftRepository drafts;

  TaskFormViewModel build({Task? task}) => TaskFormViewModel(
    ownerId: 'uidA',
    task: task,
    createTask: CreateTaskUseCase(repo),
    updateTask: UpdateTaskUseCase(repo, clock: () => fixedNow),
    loadDraft: LoadTaskDraftUseCase(drafts),
    saveDraft: SaveTaskDraftUseCase(drafts),
    clearDraft: ClearTaskDraftUseCase(drafts),
  );

  setUp(() {
    repo = FakeTaskRepository();
    drafts = FakeDraftRepository();
  });

  test('título vacío: muestra el mensaje y no guarda', () async {
    final vm = build();
    await vm.init();
    vm.dueDateChanged(DateTime(2026, 12, 22));

    await vm.submit();

    expect(vm.state.titleError, 'El título no puede estar vacío.');
    expect(vm.state.status, TaskFormStatus.editing);
    expect(repo.stored, isEmpty);
    await vm.close();
  });

  test('sin fecha límite pide elegirla', () async {
    final vm = build();
    await vm.init();
    vm.titleChanged('Ensayo');

    await vm.submit();

    expect(vm.state.dueDateError, 'Elige la fecha límite.');
    await vm.close();
  });

  test('conserva el borrador y lo recupera al volver', () async {
    final first = build();
    await first.init();
    first
      ..titleChanged('Exposición de química')
      ..dueDateChanged(DateTime(2026, 12, 23));
    await pumpEventQueue();
    await first.close();

    final second = build();
    await second.init();

    expect(second.state.restoredDraft, isTrue);
    expect(second.state.title, 'Exposición de química');
    expect(second.state.dueDate, DateTime(2026, 12, 23));
    await second.close();
  });

  test('al guardar crea la tarea y borra el borrador', () async {
    drafts.drafts['uidA'] = TaskDraft(
      title: 'Taller',
      dueDate: DateTime(2026, 12, 24),
    );
    final vm = build();
    await vm.init();

    await vm.submit();

    expect(vm.state.status, TaskFormStatus.saved);
    expect(repo.stored.single.title, 'Taller');
    expect(drafts.drafts, isEmpty);
    await vm.close();
  });

  test('editar actualiza título y fecha sin usar borradores', () async {
    repo.stored.add(buildTask());
    final vm = build(task: repo.stored.single);
    await vm.init();
    vm
      ..titleChanged('Informe corregido')
      ..dueDateChanged(DateTime(2026, 12, 28));

    await vm.submit();

    expect(repo.stored.single.title, 'Informe corregido');
    expect(repo.stored.single.dueDate, DateTime(2026, 12, 28));
    expect(drafts.drafts, isEmpty);
    await vm.close();
  });
}
