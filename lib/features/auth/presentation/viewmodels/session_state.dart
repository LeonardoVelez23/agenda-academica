import 'package:equatable/equatable.dart';

import 'package:agenda_academica/features/auth/domain/entities/app_user.dart';

enum SessionStatus { unknown, authenticated, unauthenticated }

class SessionState extends Equatable {
  const SessionState({this.status = SessionStatus.unknown, this.user});

  final SessionStatus status;
  final AppUser? user;

  @override
  List<Object?> get props => [status, user];
}
