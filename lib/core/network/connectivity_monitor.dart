/// Informa si el teléfono tiene red (contrato; la implementación está en data).
abstract interface class ConnectivityMonitor {
  Future<bool> isOnline();
  Stream<bool> get onlineChanges;
}
