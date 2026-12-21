/// Validaciones compartidas por casos de uso y formularios (Dart puro).
abstract final class Validators {
  static const taskTitleMaxLength = 120;

  /// Mensaje de error del título de una tarea, o `null` si es válido.
  static String? taskTitle(String? value) {
    final title = value?.trim() ?? '';
    if (title.isEmpty) return 'El título no puede estar vacío.';
    if (title.length > taskTitleMaxLength) {
      return 'El título admite hasta $taskTitleMaxLength caracteres.';
    }
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Escribe tu correo.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'El correo no es válido.';
    }
    return null;
  }

  static String? password(String? value) =>
      (value ?? '').isEmpty ? 'Escribe tu contraseña.' : null;
}
