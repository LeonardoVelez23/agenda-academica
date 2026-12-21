import 'package:flutter/material.dart';

/// Aviso de desconexión: la app sigue funcionando con los datos del teléfono.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, this.pendingCount = 0});

  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pending = pendingCount == 0
        ? ''
        : ' $pendingCount ${pendingCount == 1 ? 'cambio pendiente' : 'cambios pendientes'}.';
    return Semantics(
      liveRegion: true,
      child: Material(
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.cloud_off, color: scheme.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Sin conexión. Puedes seguir guardando tareas: '
                  'se sincronizarán al volver internet.$pending',
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
