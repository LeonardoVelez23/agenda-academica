import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/login_state.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/login_viewmodel.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());

  blocTest<LoginViewModel, LoginState>(
    'inicia sesión con datos válidos',
    build: () => LoginViewModel(SignInUseCase(auth)),
    act: (vm) => vm.signIn('estudiante.a@agenda.test', 'ClaveDePrueba1!'),
    expect: () => [const LoginState(loading: true), const LoginState()],
    verify: (_) => expect(auth.signInCalls, 1),
  );

  blocTest<LoginViewModel, LoginState>(
    'sin correo no llama al servidor',
    build: () => LoginViewModel(SignInUseCase(auth)),
    act: (vm) => vm.signIn('', 'x'),
    expect: () => [
      const LoginState(loading: true),
      const LoginState(failure: ValidationFailure('Escribe tu correo.')),
    ],
    verify: (_) => expect(auth.signInCalls, 0),
  );

  blocTest<LoginViewModel, LoginState>(
    'muestra el error de credenciales',
    build: () {
      auth.nextResult = const Failed(
        AuthFailure('Correo o contraseña incorrectos.'),
      );
      return LoginViewModel(SignInUseCase(auth));
    },
    act: (vm) => vm.signIn('estudiante.a@agenda.test', 'mala'),
    expect: () => [
      const LoginState(loading: true),
      const LoginState(
        failure: AuthFailure('Correo o contraseña incorrectos.'),
      ),
    ],
  );
}
