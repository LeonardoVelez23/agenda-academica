import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:agenda_academica/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:agenda_academica/features/auth/domain/usecases/watch_session_usecase.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/session_state.dart';

class SessionViewModel extends Cubit<SessionState> {
  SessionViewModel(WatchSessionUseCase watchSession, this._signOut)
    : super(const SessionState()) {
    _subscription = watchSession().listen(
      (user) => emit(
        user == null
            ? const SessionState(status: SessionStatus.unauthenticated)
            : SessionState(status: SessionStatus.authenticated, user: user),
      ),
    );
  }

  final SignOutUseCase _signOut;
  late final StreamSubscription<void> _subscription;

  Future<void> signOut() => _signOut();

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
