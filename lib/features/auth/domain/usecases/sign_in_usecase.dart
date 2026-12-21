import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/core/utils/validators.dart';
import 'package:agenda_academica/features/auth/domain/entities/app_user.dart';
import 'package:agenda_academica/features/auth/domain/repositories/auth_repository.dart';

class SignInUseCase {
  const SignInUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AppUser>> call({
    required String email,
    required String password,
  }) async {
    final error = Validators.email(email) ?? Validators.password(password);
    if (error != null) return Failed(ValidationFailure(error));
    return _repository.signIn(email: email.trim(), password: password);
  }
}
