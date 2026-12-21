import 'package:flutter_test/flutter_test.dart';

import 'package:agenda_academica/core/utils/validators.dart';

void main() {
  group('Validators.taskTitle', () {
    test('rechaza el título vacío o con solo espacios', () {
      expect(Validators.taskTitle(''), 'El título no puede estar vacío.');
      expect(Validators.taskTitle('   '), 'El título no puede estar vacío.');
      expect(Validators.taskTitle(null), isNotNull);
    });

    test('rechaza más de 120 caracteres', () {
      expect(Validators.taskTitle('a' * 121), isNotNull);
      expect(Validators.taskTitle('a' * 120), isNull);
    });

    test('acepta un título normal', () {
      expect(Validators.taskTitle('Ensayo de historia'), isNull);
    });
  });

  test('Validators.email', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('no-es-correo'), isNotNull);
    expect(Validators.email('estudiante.a@agenda.test'), isNull);
  });
}
