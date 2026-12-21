import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/auth/domain/entities/app_user.dart';

abstract interface class AuthRepository {
  /// Usuario con sesión o `null`. La sesión se conserva al cerrar la app.
  Stream<AppUser?> get userChanges;

  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();
}
