import 'package:equatable/equatable.dart';

/// Error de negocio con un mensaje listo para mostrar al estudiante.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [runtimeType, message];
}

/// Dato inválido (p. ej. título vacío).
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Credenciales incorrectas o sesión inválida.
final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// El servidor negó el acceso (reglas de seguridad de Firestore).
final class PermissionFailure extends Failure {
  const PermissionFailure([
    super.message = 'No tienes permiso para acceder a estos datos.',
  ]);
}

/// Sin conexión o el servidor no respondió.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sin conexión a internet.']);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'Ocurrió un error inesperado. Intenta de nuevo.',
  ]);
}
