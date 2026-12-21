import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:agenda_academica/app/di/injection.dart';
import 'package:agenda_academica/app/router/app_routes.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/session_state.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/session_viewmodel.dart';
import 'package:agenda_academica/features/auth/presentation/views/login_view.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/task_form_viewmodel.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/tasks_viewmodel.dart';
import 'package:agenda_academica/features/tasks/presentation/views/task_form_view.dart';
import 'package:agenda_academica/features/tasks/presentation/views/tasks_view.dart';
import 'package:agenda_academica/shared/widgets/state_views.dart';

/// Decide a dónde ir según la sesión (función pura, probada aparte).
String? redirectFor(SessionStatus status, String location) {
  return switch (status) {
    SessionStatus.unknown =>
      location == AppRoutes.splash ? null : AppRoutes.splash,
    SessionStatus.unauthenticated =>
      location == AppRoutes.login ? null : AppRoutes.login,
    SessionStatus.authenticated =>
      location == AppRoutes.splash || location == AppRoutes.login
          ? AppRoutes.tasks
          : null,
  };
}

GoRouter createRouter(SessionViewModel session) => GoRouter(
  initialLocation: AppRoutes.splash,
  refreshListenable: _StreamListenable(session.stream),
  redirect: (context, state) =>
      redirectFor(session.state.status, state.matchedLocation),
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) =>
          const Scaffold(body: LoadingView(message: 'Abriendo tu agenda…')),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<LoginViewModel>(),
        child: const LoginView(),
      ),
    ),
    GoRoute(
      path: AppRoutes.tasks,
      builder: (context, state) {
        final user = session.state.user!;
        return BlocProvider(
          key: ValueKey(user.id),
          create: (_) => sl<TasksViewModel>(param1: user.id)..start(),
          child: TasksView(
            userEmail: user.email,
            onCreate: () => context.push(AppRoutes.newTask),
            onEdit: (task) => context.push(AppRoutes.editTask, extra: task),
            onSignOut: session.signOut,
          ),
        );
      },
      routes: [
        GoRoute(
          path: 'nueva',
          builder: (context, state) => _form(context, session, null),
        ),
        GoRoute(
          path: 'editar',
          redirect: (context, state) =>
              state.extra is Task ? null : AppRoutes.tasks,
          builder: (context, state) =>
              _form(context, session, state.extra! as Task),
        ),
      ],
    ),
  ],
);

Widget _form(
  BuildContext context,
  SessionViewModel session,
  Task? task,
) => BlocProvider(
  create: (_) =>
      sl<TaskFormViewModel>(param1: session.state.user!.id, param2: task)
        ..init(),
  child: TaskFormView(
    onDone: ({required bool offline}) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            offline
                ? 'Guardada en el teléfono. Se sincronizará al volver internet.'
                : 'Tarea guardada.',
          ),
        ),
      );
      context.pop();
    },
  ),
);

/// Avisa a go_router cada vez que cambia la sesión.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
