import 'package:equatable/equatable.dart';

import 'package:agenda_academica/core/errors/failure.dart';

class LoginState extends Equatable {
  const LoginState({this.loading = false, this.failure});

  final bool loading;
  final Failure? failure;

  @override
  List<Object?> get props => [loading, failure];
}
