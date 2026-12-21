import 'package:firebase_auth/firebase_auth.dart';

import 'package:agenda_academica/core/errors/failure.dart';
import 'package:agenda_academica/core/utils/result.dart';
import 'package:agenda_academica/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:agenda_academica/features/auth/domain/entities/app_user.dart';
import 'package:agenda_academica/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  static AppUser _toEntity(User user) =>
      AppUser(id: user.uid, email: user.email ?? '');

  @override
  Stream<AppUser?> get userChanges =>
      _remote.authStateChanges().map((u) => u == null ? null : _toEntity(u));

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return Success(_toEntity(await _remote.signIn(email, password)));
    } on FirebaseAuthException catch (e) {
      return Failed(_failure(e.code));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  }

  @override
  Future<void> signOut() => _remote.signOut();

  static Failure _failure(String code) => switch (code) {
    'invalid-email' => const AuthFailure('El correo no es válido.'),
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => const AuthFailure('Correo o contraseña incorrectos.'),
    'user-disabled' => const AuthFailure('Esta cuenta está deshabilitada.'),
    'too-many-requests' => const AuthFailure(
      'Demasiados intentos. Espera un momento y vuelve a intentar.',
    ),
    'network-request-failed' => const NetworkFailure(
      'Sin conexión a internet. Conéctate para iniciar sesión.',
    ),
    _ => const UnexpectedFailure('No se pudo iniciar sesión.'),
  };
}
