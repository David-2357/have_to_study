# Sistema de Códigos de Error y Diagnóstico para Testers (`HTS-*`)

Este documento es la referencia técnica para interpretar cualquier código de error que un usuario o beta tester envíe junto con la descripción de lo que estaba haciendo.

---

## 1. Estructura del Código

Cada incidencia genera un identificador determinista auto-descriptivo sin exponer datos personales ni requerir conexión a Internet:

```text
HTS-<CÓDIGO>-<ORIGEN>-<FIRMA>
```

Ejemplo real:
```text
HTS-BKP202-SET-4B9E
```

| Segmento | Ejemplo | Significado técnico |
|---|---|---|
| **`HTS`** | `HTS` | Prefijo fijo de *Have to Study*. |
| **`<CÓDIGO>`** | `BKP202` | **Qué falló y de qué manera:** categoría funcional (`DB`, `BKP`, `FIL`, `NTF`, `TMR`, `VAL`, `UI`, `SYS`) + número exacto del catálogo. |
| **`<ORIGEN>`** | `SET` | **Dónde ocurrió:** etiqueta de 3 letras del módulo o pantalla activa cuando saltó la excepción. |
| **`<FIRMA>`** | `4B9E` | **Huella hexadecimal determinista (FNV-1a 16-bit):** calculada sobre `código + origen + tipo de excepción + archivo.dart:línea`. Dos testers que sufran el mismo fallo en la misma línea enviarán **exactamente la misma firma**. |

Además, si el tester pulsa **«Ver detalles técnicos → Copiar informe»** o **«Enviar código»**, recibes también el archivo y línea exactos (`Ubicación: backup_service.dart:123`), la clase de excepción (`FormatException`) y la hora local.

---

## 2. Tabla de Etiquetas de Origen (`<ORIGEN>`)

| Etiqueta | Módulo / Superficie | Archivos principales asociados |
|---|---|---|
| `APP` | Arranque y Núcleo | `lib/main.dart`, `lib/app/` |
| `POM` | Temporizador Pomodoro / Cronómetro | `lib/features/pomodoro/presentation/pomodoro_screen.dart`, `PomodoroNotifier`, `UnboundedSessionNotifier` |
| `SES` | Sesión Activa | `lib/features/pomodoro/presentation/active_session_screen.dart` |
| `SUB` | Asignaturas y Cierre de Curso | `lib/features/subjects/`, `SubjectsNotifier` |
| `EVT` | Actividades, Exámenes y Entregas | `lib/features/academic_events/`, `AcademicEventsNotifier` |
| `CAL` | Calendario Académico | `lib/features/calendar/presentation/calendar_screen.dart` |
| `STA` | Estadísticas | `lib/features/statistics/presentation/statistics_screen.dart` |
| `PRF` | Perfil y Avatar | `lib/features/profile/presentation/profile_screen.dart`, `ProfileNotifier` |
| `SET` | Ajustes y Copias de Seguridad | `lib/features/settings/presentation/settings_screen.dart`, `BackupService` |
| `ONB` | Asistente de Bienvenida | `lib/features/onboarding/presentation/onboarding_screen.dart` |
| `DB0` | Capa DAO / SQLite Drift | `lib/data/database/` |

---

## 3. Catálogo Completo de Códigos (`<CÓDIGO>`)

### `DB100` — Base de Datos Local SQLite / Drift
| Código | Severidad | Cómo está fallando el código | Dónde revisar |
|---|---|---|---|
| `DB101` | Error | Fallo al abrir la conexión SQLite o al ejecutar la migración `onUpgrade` (`v1 → v2`). | `lib/data/database/app_database.dart` (`_openConnection`, `migration`) |
| `DB102` | Error | Violación de `FOREIGN KEY` o `UNIQUE` al insertar/actualizar una entidad cuya relación ya fue borrada. | `lib/data/database/daos/*.dart` |
| `DB103` | Error | Escritura bloqueada en SQLite (`SQLITE_FULL`, `SQLITE_BUSY`, `SQLITE_IOERR`) por falta de almacenamiento o bloqueo de fichero. | `app_database.dart` / almacenamiento del dispositivo |
| `DB104` | Error | Excepción al consultar tablas locales o deserializar filas SQLite. | `lib/data/database/daos/*.dart` |
| `DB105` | Error | Fallo durante `clearAllData()` al borrar todos los datos locales desde Ajustes. | `settings_screen.dart` (`_confirmResetAll`), `app_database.dart` |

### `BKP200` — Copias de Seguridad e Importación / Exportación JSON
| Código | Severidad | Cómo está fallando el código | Dónde revisar |
|---|---|---|---|
| `BKP201` | Aviso | `jsonDecode` lanzó `FormatException`: archivo `.json` truncado, mal formado o editado a mano con errores de sintaxis. | `BackupService._decodeJsonStrict` (`backup_service.dart`) |
| `BKP202` | Aviso | El JSON es sintácticamente válido, pero no contiene secciones de Have to Study o algún elemento de `subjects`/`academicEvents`/`focusSessions` no es un mapa válido. | `BackupService._validateBackupMap` (`backup_service.dart`) |
| `BKP203` | Aviso | El campo `version` del JSON es mayor que la versión soportada (`version > 1`). | `BackupService._validateBackupMap` (`backup_service.dart`) |
| `BKP204` | Aviso | El usuario intentó restaurar copia local sin que exista `have_to_study_local_backup.json`. | `BackupService.restoreFromLocalBackup` / `settings_screen.dart` |
| `BKP205` | Error | Fallo de escritura en disco al generar la instantánea interna `have_to_study_local_backup.json`. | `BackupService.createLocalBackup` (`backup_service.dart`) |
| `BKP206` | Error | Fallo al escribir el JSON temporal en caché o al invocar `SharePlus.instance.share`. | `BackupService.exportAndShareJson` (`backup_service.dart`) |
| `BKP207` | Error | Excepción dentro de `db.transaction` al restaurar registros importados (la transacción hace *rollback* automático protegiendo los datos previos). | `BackupService.restoreDatabaseFromJson` (`backup_service.dart`) |

### `FIL300` — Archivos del Sistema, Selector Nativo y Avatar
| Código | Severidad | Cómo está fallando el código | Dónde revisar |
|---|---|---|---|
| `FIL301` | Aviso | `FilePicker.pickFiles` lanzó `PlatformException` (selector del sistema ocupado o actividad cancelada con error). | `BackupService.pickJsonFile`, `ProfileScreen` (selector de avatar) |
| `FIL302` | Aviso | `PlatformFile.path` llegó nulo o `File.readAsString()` falló (típico cuando el usuario elige un archivo en Google Drive/nube aún no descargado localmente). | `BackupService.pickJsonFile`, `BackupService.restoreFromLocalBackup`, `ProfileScreen` |
| `FIL303` | Error | Fallo al crear el directorio `avatars/` o al copiar la imagen personalizada al almacenamiento interno de la app. | `ProfileScreen` (`profile_screen.dart`) |

### `NTF400` — Notificaciones, Zona Horaria y Alarmas
| Código | Severidad | Cómo está fallando el código | Dónde revisar |
|---|---|---|---|
| `NTF401` | Aviso | Fallo al obtener zona horaria (`FlutterTimezone`) o al inicializar `FlutterLocalNotificationsPlugin`. | `NotificationService.initialize` |
| `NTF402` | Aviso | Permiso `POST_NOTIFICATIONS` o alarmas rechazado por política del sistema Android. | `NotificationService.requestPermissions` |
| `NTF403` | Aviso | `PlatformException` al programar o cancelar una notificación local (`zonedSchedule`). | `NotificationService._zonedScheduleWithFallback` |

### `TMR500` — Temporizador Pomodoro, Cronómetro y Sesiones
| Código | Severidad | Cómo está fallando el código | Dónde revisar |
|---|---|---|---|
| `TMR501` | Error | Fallo al guardar o recuperar el estado determinista de `PomodoroStateEntries`. | `PomodoroDao`, `PomodoroNotifier` |
| `TMR502` | Error | Fallo al insertar `FocusSessionModel` o acreditar segundos/pomodoros al completar una sesión. | `FocusSessionsDao`, `PomodoroNotifier`, `UnboundedSessionNotifier` |

### `VAL600` — Validación y Reglas de Dominio
| Código | Severidad | Cómo está fallando el código | Dónde revisar |
|---|---|---|---|
| `VAL601` | Aviso | `ArgumentError` o `RangeError` (fechas invertidas, índices o duraciones fuera de límite). | Formularios de asignaturas, entregas o edición de sesión |
| `VAL602` | Aviso | `StateError` (operación ejecutada sobre una entidad eliminada o en estado inactivo). | Notifiers en `lib/core/providers.dart` |

### `UI900` / `SYS900` — Interfaz, Canales Nativos e Inesperados
| Código | Severidad | Cómo está fallando el código | Dónde revisar |
|---|---|---|---|
| `UI901` | Error | `FlutterError` no benigno durante construcción, layout o callback de un widget. | Manejador `FlutterError.onError` en `lib/main.dart` + revisar `Ubicación` en el reporte |
| `SYS902` | Error | Excepción asíncrona no capturada (`Future` / `Timer` sin `try/catch`) interceptada por `PlatformDispatcher.instance.onError`. | `lib/main.dart` + revisar `Ubicación` |
| `SYS903` | Error | `PlatformException` o `MissingPluginException` en un canal nativo distinto de notificaciones/archivos. | Plugins nativos (`wakelock_plus`, `audioplayers`, `shared_preferences`) |
| `SYS999` | Error | Excepción genérica no prevista en ninguna regla anterior. | Revisar `Excepción` y `Ubicación` en el bloque técnico o buscar por la firma de 4 caracteres |

---

## 4. Cómo Usar el Sistema desde Código Nuevo

- **En bloques `try / catch` con `BuildContext` disponible:**
  ```dart
  try {
    await operacionRiesgosa();
  } catch (e, st) {
    if (!context.mounted) return;
    await AppErrorModal.showFromException(
      context,
      e,
      st,
      origin: AppErrorOrigin.subjects,
      onRetry: operacionRiesgosa,
    );
  }
  ```
- **En servicios de dominio o datos sin `BuildContext`:**
  Lanza `AppException(AppErrorCode.db102, origin: AppErrorOrigin.database, cause: e)` (o `AppFormatException` si extiende `FormatException`). El modal conservará exactamente ese código cuando la capa de presentación o el listener global lo capture.
- **Consulta posterior por el tester:**
  Los últimos 15 códigos quedan guardados localmente en **Ajustes → Diagnóstico y Soporte**, por si el tester cerró el modal antes de copiar el código.
