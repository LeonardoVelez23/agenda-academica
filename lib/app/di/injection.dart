import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:agenda_academica/core/network/connectivity_monitor.dart';
import 'package:agenda_academica/core/network/connectivity_plus_monitor.dart';
import 'package:agenda_academica/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:agenda_academica/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:agenda_academica/features/auth/domain/repositories/auth_repository.dart';
import 'package:agenda_academica/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:agenda_academica/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:agenda_academica/features/auth/domain/usecases/watch_session_usecase.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:agenda_academica/features/auth/presentation/viewmodels/session_viewmodel.dart';
import 'package:agenda_academica/features/tasks/data/datasources/task_draft_local_datasource.dart';
import 'package:agenda_academica/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:agenda_academica/features/tasks/data/repositories/task_draft_repository_impl.dart';
import 'package:agenda_academica/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:agenda_academica/features/tasks/domain/entities/task.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_draft_repository.dart';
import 'package:agenda_academica/features/tasks/domain/repositories/task_repository.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/task_draft_usecases.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/toggle_task_status_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:agenda_academica/features/tasks/domain/usecases/watch_tasks_usecase.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/task_form_viewmodel.dart';
import 'package:agenda_academica/features/tasks/presentation/viewmodels/tasks_viewmodel.dart';
import 'package:agenda_academica/shared/viewmodels/connectivity_viewmodel.dart';

/// Localizador de servicios. Es el único lugar que conoce las implementaciones
/// concretas (Firebase, connectivity_plus, SharedPreferences).
final sl = GetIt.instance;

void configureDependencies() {
  // Externos. Firestore guarda una caché local y una cola de escrituras para
  // trabajar sin conexión.
  final firestore = FirebaseFirestore.instance
    ..settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  sl
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<FirebaseFirestore>(() => firestore)
    ..registerLazySingleton<ConnectivityMonitor>(
      () => ConnectivityPlusMonitor(Connectivity()),
    )
    // Auth
    ..registerLazySingleton(() => AuthRemoteDataSource(sl()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerFactory(() => SignInUseCase(sl()))
    ..registerFactory(() => SignOutUseCase(sl()))
    ..registerFactory(() => WatchSessionUseCase(sl()))
    ..registerFactory(() => SessionViewModel(sl(), sl()))
    ..registerFactory(() => LoginViewModel(sl()))
    // Tareas
    ..registerLazySingleton(() => TaskRemoteDataSource(sl()))
    ..registerLazySingleton(
      () => TaskDraftLocalDataSource(SharedPreferencesAsync()),
    )
    ..registerLazySingleton<TaskRepository>(() => TaskRepositoryImpl(sl()))
    ..registerLazySingleton<TaskDraftRepository>(
      () => TaskDraftRepositoryImpl(sl()),
    )
    ..registerFactory(() => WatchTasksUseCase(sl()))
    ..registerFactory(() => CreateTaskUseCase(sl()))
    ..registerFactory(() => UpdateTaskUseCase(sl()))
    ..registerFactory(() => ToggleTaskStatusUseCase(sl()))
    ..registerFactory(() => DeleteTaskUseCase(sl()))
    ..registerFactory(() => LoadTaskDraftUseCase(sl()))
    ..registerFactory(() => SaveTaskDraftUseCase(sl()))
    ..registerFactory(() => ClearTaskDraftUseCase(sl()))
    ..registerFactoryParam<TasksViewModel, String, void>(
      (ownerId, _) => TasksViewModel(
        ownerId: ownerId,
        watchTasks: sl(),
        toggleStatus: sl(),
        deleteTask: sl(),
      ),
    )
    ..registerFactoryParam<TaskFormViewModel, String, Task?>(
      (ownerId, task) => TaskFormViewModel(
        ownerId: ownerId,
        task: task,
        createTask: sl(),
        updateTask: sl(),
        loadDraft: sl(),
        saveDraft: sl(),
        clearDraft: sl(),
      ),
    )
    // Compartidos
    ..registerFactory(() => ConnectivityViewModel(sl()));
}
