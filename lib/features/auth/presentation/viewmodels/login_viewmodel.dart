import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/login_state.dart';

class LoginViewModel extends Cubit<LoginState> {
  LoginViewModel(this._signIn) : super(const LoginState());

  final SignInUseCase _signIn;

  Future<void> signIn(String email, String password) async {
    if (state.loading) return;
    emit(const LoginState(loading: true));
    final result = await _signIn(email: email, password: password);
    if (isClosed) return;
    emit(switch (result) {
      Success() => const LoginState(),
      Failed(:final failure) => LoginState(failure: failure),
    });
  }
}
