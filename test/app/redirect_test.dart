import 'package:flutter_test/flutter_test.dart';

import 'package:agenda_academica/app/router/app_router.dart';
import 'package:agenda_academica/app/router/app_routes.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/session_state.dart';

void main() {
  test('sin saber la sesión espera en el splash', () {
    expect(
      redirectFor(SessionStatus.unknown, AppRoutes.tasks),
      AppRoutes.splash,
    );
    expect(redirectFor(SessionStatus.unknown, AppRoutes.splash), isNull);
  });

  test('sin sesión no entra a las tareas', () {
    expect(
      redirectFor(SessionStatus.unauthenticated, AppRoutes.tasks),
      AppRoutes.login,
    );
    expect(
      redirectFor(SessionStatus.unauthenticated, AppRoutes.newTask),
      AppRoutes.login,
    );
    expect(redirectFor(SessionStatus.unauthenticated, AppRoutes.login), isNull);
  });

  test('con sesión va a las tareas y puede abrir el formulario', () {
    expect(
      redirectFor(SessionStatus.authenticated, AppRoutes.login),
      AppRoutes.tasks,
    );
    expect(
      redirectFor(SessionStatus.authenticated, AppRoutes.splash),
      AppRoutes.tasks,
    );
    expect(redirectFor(SessionStatus.authenticated, AppRoutes.newTask), isNull);
  });
}
