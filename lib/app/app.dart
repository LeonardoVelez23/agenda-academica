import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:agenda_academica/app/di/injection.dart';
import 'package:agenda_academica/app/router/app_router.dart';
import 'package:agenda_academica/app/theme/app_theme.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/session_viewmodel.dart';
import 'package:agenda_academica/shared/viewmodels/connectivity_viewmodel.dart';

class AgendaApp extends StatefulWidget {
  const AgendaApp({super.key});

  @override
  State<AgendaApp> createState() => _AgendaAppState();
}

class _AgendaAppState extends State<AgendaApp> {
  late final SessionViewModel _session = sl<SessionViewModel>();
  late final GoRouter _router = createRouter(_session);

  @override
  void dispose() {
    _router.dispose();
    _session.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _session),
      BlocProvider(create: (_) => sl<ConnectivityViewModel>()),
    ],
    child: MaterialApp.router(
      title: 'Agenda académica',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
    ),
  );
}
