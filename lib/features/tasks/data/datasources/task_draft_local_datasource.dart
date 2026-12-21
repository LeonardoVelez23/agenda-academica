import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Guarda el borrador del formulario en el teléfono (por estudiante).
class TaskDraftLocalDataSource {
  TaskDraftLocalDataSource(this._prefs);

  final SharedPreferencesAsync _prefs;

  static String _key(String ownerId) => 'task_draft_$ownerId';

  Future<Map<String, dynamic>?> read(String ownerId) async {
    final raw = await _prefs.getString(_key(ownerId));
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } on FormatException {
      return null;
    }
  }

  Future<void> write(String ownerId, Map<String, dynamic> json) =>
      _prefs.setString(_key(ownerId), jsonEncode(json));

  Future<void> remove(String ownerId) => _prefs.remove(_key(ownerId));
}
