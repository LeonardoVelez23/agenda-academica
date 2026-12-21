import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:agenda_academica/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/task_draft_usecases.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/toggle_task_status_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/watch_tasks_usecase.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/task_form_viewmodel.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/tasks_viewmodel.dart';
import 'package:agenda_academica/features/tasks/presentation/views/task_form_view.dart';
import 'package:agenda_academica/features/tasks/presentation/views/tasks_view.dart';
import 'package:agenda_academica/shared/viewmodels/connectivity_viewmodel.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeTaskRepository repo;
  late FakeConnectivityMonitor network;

  setUpAll(() => initializeDateFormatting('es'));
  setUp(() {
    repo = FakeTaskRepository();
    network = FakeConnectivityMonitor();
  });

  Widget host(Widget child, {required List<BlocProvider> providers}) =>
      MultiBlocProvider(
        providers: [
          BlocProvider<ConnectivityViewModel>(
            create: (_) => ConnectivityViewModel(network),
          ),
          ...providers,
        ],
        child: MaterialApp(home: child),
      );

  Widget tasksScreen() => host(
    TasksView(
      userEmail: 'estudiante.a@agenda.test',
      onCreate: () {},
      onEdit: (_) {},
      onSignOut: () {},
    ),
    providers: [
      BlocProvider<TasksViewModel>(
        create: (_) => TasksViewModel(
          ownerId: 'uidA',
          watchTasks: WatchTasksUseCase(repo),
          toggleStatus: ToggleTaskStatusUseCase(repo),
          deleteTask: DeleteTaskUseCase(repo),
        )..start(),
      ),
    ],
  );

  testWidgets('sin tareas muestra el estado vacío', (tester) async {
    await tester.pumpWidget(tasksScreen());
    await tester.pumpAndSettle();

    expect(find.text('Aún no tienes tareas'), findsOneWidget);
  });

  testWidgets('eliminar pide confirmación', (tester) async {
    repo.stored.add(buildTask(title: 'Ensayo'));
    await tester.pumpWidget(tasksScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Eliminar «Ensayo»'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar tarea?'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.stored, hasLength(1));

    await tester.tap(find.byTooltip('Eliminar «Ensayo»'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_delete')));
    await tester.pumpAndSettle();
    expect(repo.stored, isEmpty);
    expect(find.text('Aún no tienes tareas'), findsOneWidget);
  });

  testWidgets('sin conexión avisa y muestra lo pendiente de sincronizar', (
    tester,
  ) async {
    network.online = false;
    repo.stored.add(buildTask(pendingSync: true));
    await tester.pumpWidget(tasksScreen());
    await tester.pumpAndSettle();

    expect(find.textContaining('Sin conexión'), findsOneWidget);
    expect(find.textContaining('1 cambio pendiente'), findsOneWidget);
    expect(find.text('Sin sincronizar'), findsOneWidget);

    network.set(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('Sin conexión'), findsNothing);
  });

  testWidgets('el formulario rechaza el título vacío con un mensaje claro', (
    tester,
  ) async {
    var done = false;
    final drafts = FakeDraftRepository();
    await tester.pumpWidget(
      host(
        TaskFormView(onDone: ({required offline}) => done = true),
        providers: [
          BlocProvider<TaskFormViewModel>(
            create: (_) => TaskFormViewModel(
              ownerId: 'uidA',
              createTask: CreateTaskUseCase(repo),
              updateTask: UpdateTaskUseCase(repo),
              loadDraft: LoadTaskDraftUseCase(drafts),
              saveDraft: SaveTaskDraftUseCase(drafts),
              clearDraft: ClearTaskDraftUseCase(drafts),
            )..init(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('task_save')));
    await tester.pumpAndSettle();

    expect(find.text('El título no puede estar vacío.'), findsOneWidget);
    expect(find.text('Elige la fecha límite.'), findsOneWidget);
    expect(done, isFalse);
    expect(repo.stored, isEmpty);
  });
}
