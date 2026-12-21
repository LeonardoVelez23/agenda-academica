# Agenda académica en la nube

Actividad formativa #1 — app móvil en **Flutter** para gestionar tareas académicas en **Cloud Firestore**, con inicio de sesión (**Firebase Authentication**), permisos por **reglas de seguridad** y trabajo **sin conexión**.

## 1. Solución elegida

| Pregunta | Respuesta |
|---|---|
| **¿Ventajas de la nube frente a lo local?** | Las tareas no se pierden al cambiar o perder el teléfono; se ven desde varios dispositivos con la misma cuenta; respaldo, disponibilidad y escalado los gestiona el proveedor. |
| **¿Qué servicios necesita?** | Firebase Authentication (correo y contraseña), Cloud Firestore (base de datos con caché local y cola de escrituras) y las reglas de seguridad de Firestore. |
| **¿SQL o NoSQL?** | **NoSQL (Firestore).** El modelo es simple (una colección `tareas`, sin uniones); el SDK trae **persistencia sin conexión y sincronización automática** (requisito del modo avión) y las **reglas** permiten autorizar por documento según `request.auth.uid`. Con Supabase (SQL) habría RLS, pero la sincronización sin conexión habría que programarla. |
| **¿Qué responsabilidades conservamos?** | Escribir y probar las reglas de seguridad, no publicar credenciales secretas, proteger las cuentas, validar los datos, controlar costos (lecturas/escrituras) y respetar la privacidad de los estudiantes. Google cuida la infraestructura (modelo de responsabilidad compartida). |

## 2. Modelo de datos

Colección **`tareas`** (un documento por tarea):

| Campo | Tipo | Propósito |
|---|---|---|
| *id del documento* | string | **Identificador**: distingue cada tarea |
| `propietario` | string | **Propietario**: `uid` del estudiante (Firebase Auth) |
| `titulo` | string (1–120, no vacío) | **Título**: actividad pendiente |
| `estado` | `pendiente` \| `completa` | **Estado** |
| `fechaLimite` | timestamp | **Fecha límite** de entrega |
| `creadaEn` / `actualizadaEn` | timestamp | Auditoría y orden |

Índice compuesto: `propietario ASC, fechaLimite ASC` (`firestore.indexes.json`).

## 3. Seguridad (autorización en el servidor)

`firestore.rules`: solo el dueño puede leer, crear, modificar o eliminar su tarea; se valida que `propietario == request.auth.uid`, que el título no esté vacío (`.*\S.*`), los tipos, los campos permitidos y que `creadaEn` no cambie. Todo lo demás está cerrado. **Ocultar botones en la app no protege los datos: las reglas sí.**

Comprobado contra el proyecto real con `tool/probar_reglas.py` (cuentas A y B):

| Caso | HTTP |
|---|---|
| A crea / lee / elimina su tarea | 200 |
| B lee, consulta, modifica o elimina la tarea de A | 403 |
| B crea una tarea a nombre de A | 403 |
| A crea una tarea con título vacío | 403 |
| Sin sesión lee una tarea | 403 |

## 4. Sin conexión

- Firestore guarda una **caché local** y una **cola de escrituras** (`persistenceEnabled: true`). Sin red, crear, completar, editar o eliminar se aplica en el teléfono al instante y se envía al volver la conexión.
- La app **avisa la desconexión** (`connectivity_plus`) con el número de cambios pendientes, y marca cada tarea no confirmada con «Sin sincronizar» (`hasPendingWrites`).
- El formulario conserva un **borrador** en el teléfono (`shared_preferences`) hasta guardar.
- La sesión de Firebase Auth persiste: al reabrir la app sin red se ve la agenda desde la caché.

## 5. Pruebas y evidencias (resultado real, emulador Pixel 4, Android)

| Prueba | Esperado | Resultado real |
|---|---|---|
| Crear una tarea con la cuenta A | Se guarda y aparece en su listado | ✅ Aparece en el listado y en Firestore |
| Consultar desde la cuenta B | No accede a las tareas de A | ✅ B ve su lista vacía; las reglas devuelven 403 (lectura, consulta, edición y borrado) |
| Enviar un título vacío | Rechaza con mensaje claro | ✅ «El título no puede estar vacío.» (y 403 en el servidor) |
| Activar modo avión | Avisa sin cerrarse y permite guardar | ✅ Aviso rojo; se crea una tarea y se completa otra, ambas con «Sin sincronizar» (2 cambios pendientes) |
| Recuperar la conexión | Sincroniza con la base de datos | ✅ Desaparece «Sin sincronizar»; la tarea está en el servidor |
| Cerrar y abrir la app | Recupera las tareas | ✅ Reabierta **sin red**, muestra la tarea y el cambio pendiente |

Las capturas están en la presentación (muestran los correos de las cuentas de prueba, por eso no se suben al repositorio). Pruebas automáticas: `flutter test` (31 pruebas: validaciones, casos de uso, ViewModels, modelo de Firestore, redirección y widgets de listado/formulario).

## 6. Reflexión

- **Autenticación vs. autorización:** autenticación es comprobar *quién eres* (correo y contraseña → `uid`); autorización es decidir *qué puedes hacer* (las reglas solo permiten tus propias tareas).
- **Dos dispositivos modifican la misma tarea:** Firestore aplica *la última escritura gana* por documento; el cambio que llegue último al servidor sobrescribe al otro. Mejoras: transacciones o comparar `actualizadaEn` antes de escribir, o actualizar solo los campos cambiados.
- **Lecturas/escrituras innecesarias:** escuchar la colección completa sin filtro, recrear el listener en cada reconstrucción, guardar en cada tecla en la nube (por eso el borrador es local) o leer documento por documento en vez de una consulta.
- **Antes de publicar:** registro y recuperación de contraseña, App Check, paginación, pruebas de reglas en el emulador dentro del CI, política de privacidad, ícono propio, notificaciones de vencimiento y resolución de conflictos.

## Arquitectura

Clean Architecture por features + MVVM (Cubit) y principios SOLID:

```
lib/
├── app/          di/ (get_it), router/ (go_router), theme/
├── core/         errors/ (Failure), network/ (ConnectivityMonitor), utils/ (Result, Validators)
├── shared/       viewmodels/ (ConnectivityViewModel), widgets/
└── features/
    ├── auth/     data/ (FirebaseAuth) · domain/ (AppUser, AuthRepository, casos de uso) · presentation/
    └── tasks/    data/ (Firestore, SharedPreferences) · domain/ (Task, TaskRepository, casos de uso) · presentation/
```

- `domain` es Dart puro (no conoce Firebase); `presentation` solo usa casos de uso; `data` implementa los contratos.
- Solo `app/di/injection.dart` crea las implementaciones concretas; las pruebas usan dobles en memoria (`test/helpers/fakes.dart`).

## Ejecutar

```bash
flutter pub get
flutter run          # Android o iOS
flutter test
flutter analyze
```

Desplegar reglas e índices: `firebase deploy --only firestore,auth` (proyecto en `.firebaserc`).

> `lib/firebase_options.dart` y `android/app/google-services.json` contienen la configuración pública del cliente (la API key de Firebase identifica el proyecto, no es un secreto); la protección de los datos está en las reglas. Las contraseñas de las cuentas de prueba no están en el repositorio.
