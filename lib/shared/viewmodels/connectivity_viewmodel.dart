import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:agenda_academica/core/network/connectivity_monitor.dart';

/// Estado: `true` con conexión. Empieza optimista y se corrige al consultar.
class ConnectivityViewModel extends Cubit<bool> {
  ConnectivityViewModel(this._monitor) : super(true) {
    _subscription = _monitor.onlineChanges.listen(_set);
    unawaited(_monitor.isOnline().then(_set));
  }

  final ConnectivityMonitor _monitor;
  late final StreamSubscription<bool> _subscription;

  void _set(bool online) {
    if (!isClosed) emit(online);
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
