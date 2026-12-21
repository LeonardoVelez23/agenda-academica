import 'package:agenda_academica/features/auth/domain/entities/app_user.dart';
import 'package:agenda_academica/features/auth/domain/repositories/auth_repository.dart';

class WatchSessionUseCase {
  const WatchSessionUseCase(this._repository);

  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.userChanges;
}
