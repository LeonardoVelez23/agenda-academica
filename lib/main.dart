import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:agenda_academica/app/app.dart';
import 'package:agenda_academica/app/di/injection.dart';
import 'package:agenda_academica/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('es');
  configureDependencies();
  runApp(const AgendaApp());
}
