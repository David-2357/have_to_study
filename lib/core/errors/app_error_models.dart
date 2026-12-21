import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../l10n/generated/app_localizations.dart';

/// Severidad visual y semántica del incidente para adaptar tono e icono.
enum AppErrorSeverity {
  /// Incidencia recuperable causada por archivo externo, formato o permiso del sistema.
  warning,

  /// Fallo de persistencia, sistema de archivos interno o ejecución inesperada.
  error,
}

/// Módulo o superficie funcional donde se originó el error (3 caracteres en el código).
enum AppErrorOrigin {
  app('APP', 'Arranque y Núcleo'),
  pomodoro('POM', 'Temporizador Pomodoro'),
  activeSession('SES', 'Sesión Activa'),
  subjects('SUB', 'Asignaturas y Curso'),
  events('EVT', 'Actividades y Entregas'),
  calendar('CAL', 'Calendario'),
  statistics('STA', 'Estadísticas'),
  profile('PRF', 'Perfil y Avatar'),
  settings('SET', 'Ajustes y Copias'),
  onboarding('ONB', 'Bienvenida'),
  database('DB0', 'Base de Datos Local');

  final String tag;
  final String label;

  const AppErrorOrigin(this.tag, this.label);

  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case AppErrorOrigin.app:
        return l10n.errOriginApp;
      case AppErrorOrigin.pomodoro:
        return l10n.errOriginPomodoro;
      case AppErrorOrigin.activeSession:
        return l10n.errOriginActiveSession;
      case AppErrorOrigin.subjects:
        return l10n.errOriginSubjects;
      case AppErrorOrigin.events:
        return l10n.errOriginEvents;
      case AppErrorOrigin.calendar:
        return l10n.errOriginCalendar;
      case AppErrorOrigin.statistics:
        return l10n.errOriginStatistics;
      case AppErrorOrigin.profile:
        return l10n.errOriginProfile;
      case AppErrorOrigin.settings:
        return l10n.errOriginSettings;
      case AppErrorOrigin.onboarding:
        return l10n.errOriginOnboarding;
      case AppErrorOrigin.database:
        return l10n.errOriginDatabase;
    }
  }

  static AppErrorOrigin fromTag(String? raw) {
    if (raw == null || raw.isEmpty) return AppErrorOrigin.app;
    for (final origin in AppErrorOrigin.values) {
      if (origin.tag == raw) return origin;
    }
    return AppErrorOrigin.app;
  }

  static AppErrorOrigin fromRoute(String? routePath) {
    if (routePath == null || routePath.isEmpty) return AppErrorOrigin.app;
    if (routePath.startsWith('/pomodoro')) return AppErrorOrigin.pomodoro;
    if (routePath.startsWith('/session')) return AppErrorOrigin.activeSession;
    if (routePath.startsWith('/studies') ||
        routePath.startsWith('/create-subject') ||
        routePath.startsWith('/subject-detail') ||
        routePath.startsWith('/course-closure')) {
      return AppErrorOrigin.subjects;
    }
    if (routePath.startsWith('/calendar')) return AppErrorOrigin.calendar;
    if (routePath.startsWith('/statistics')) return AppErrorOrigin.statistics;
    if (routePath.startsWith('/profile')) return AppErrorOrigin.profile;
    if (routePath.startsWith('/settings') ||
        routePath.startsWith('/feedback')) {
      return AppErrorOrigin.settings;
    }
    if (routePath.startsWith('/onboarding')) return AppErrorOrigin.onboarding;
    return AppErrorOrigin.app;
  }
}

/// Catálogo determinista de errores de Have to Study.
///
/// Cada entrada redacta su texto siguiendo las directrices UX de Impeccable:
/// 1. Qué falló (`title`), 2. Por qué ocurrió cuando aporta claridad (`message`),
/// y 3. Qué paso concreto permite recuperarse (`recovery`).
enum AppErrorCode {
  // --- 100: Base de Datos SQLite / Drift ---
  db101(
    code: 'DB101',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Fallo de apertura o migración en SQLite/Drift',
    title: 'No se pudo abrir tu base de datos local',
    message:
        'El almacenamiento interno de la aplicación no respondió al iniciar o actualizar los datos.',
    recovery:
        'Cierra la aplicación por completo y vuelve a abrirla. Si persiste, comprueba que tengas espacio libre en el teléfono.',
  ),
  db102(
    code: 'DB102',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Conflicto de integridad o clave foránea en SQLite',
    title: 'No se pudieron guardar los cambios',
    message:
        'Se detectó una referencia a una asignatura o actividad que ya no existe.',
    recovery:
        'Vuelve a la pantalla anterior para actualizar el listado e inténtalo de nuevo.',
  ),
  db103(
    code: 'DB103',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Fallo de escritura o falta de espacio en SQLite',
    title: 'No se pudo escribir en la memoria del dispositivo',
    message:
        'El sistema bloqueó el guardado local o no queda espacio disponible.',
    recovery:
        'Libera espacio de almacenamiento en tu dispositivo y repite la acción.',
  ),
  db104(
    code: 'DB104',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Error de lectura o consulta en base de datos local',
    title: 'No se pudieron cargar tus datos guardados',
    message:
        'Ocurrió un problema al leer tus asignaturas, entregas o historial de estudio.',
    recovery:
        'Reinicia la aplicación. Si cuentas con una copia local, puedes restaurarla desde Ajustes.',
  ),
  db105(
    code: 'DB105',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Fallo en el borrado o restablecimiento transaccional',
    title: 'No se completó el restablecimiento de datos',
    message:
        'Una operación activa impidió limpiar por completo el almacenamiento interno.',
    recovery:
        'Detén cualquier sesión de estudio en curso y vuelve a intentarlo desde Ajustes.',
  ),

  // --- 200: Copias de Seguridad y JSON ---
  bkp201(
    code: 'BKP201',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'Sintaxis JSON corrupta o truncada al importar',
    title: 'El archivo seleccionado no es un JSON válido',
    message:
        'El archivo está incompleto o su formato de texto ha sido alterado.',
    recovery:
        'Selecciona un archivo .json generado desde «Exportar» en Have to Study sin editarlo manualmente.',
  ),
  bkp202(
    code: 'BKP202',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'Estructura JSON incompatible o registros corruptos',
    title: 'Este archivo no corresponde a una copia de Have to Study',
    message:
        'El documento no incluye las secciones de asignaturas o sesiones esperadas, o contiene elementos dañados.',
    recovery:
        'Elige un archivo de copia de seguridad exportado desde la aplicación.',
  ),
  bkp203(
    code: 'BKP203',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'Versión de esquema de copia superior a la soportada',
    title: 'Esta copia requiere actualizar la aplicación',
    message:
        'El respaldo se generó con una versión más reciente de Have to Study.',
    recovery:
        'Actualiza la aplicación desde Google Play y vuelve a importar el archivo.',
  ),
  bkp204(
    code: 'BKP204',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'Archivo de copia local inexistente al restaurar',
    title: 'No se encontró ninguna copia local guardada',
    message:
        'Aún no se ha generado un respaldo interno en este dispositivo o ya fue eliminado.',
    recovery:
        'Crea primero una copia local en Ajustes o utiliza «Importar desde archivo JSON».',
  ),
  bkp205(
    code: 'BKP205',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Fallo de E/S al escribir have_to_study_local_backup.json',
    title: 'No se pudo guardar la copia de seguridad local',
    message:
        'El sistema impidió escribir el archivo de respaldo en el directorio interno.',
    recovery:
        'Comprueba el espacio libre de tu teléfono e inténtalo de nuevo.',
  ),
  bkp206(
    code: 'BKP206',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Fallo al generar archivo temporal o invocar SharePlus',
    title: 'No se pudo exportar el archivo JSON',
    message:
        'Falló la preparación del documento temporal o la apertura del menú para compartir.',
    recovery:
        'Vuelve a pulsar exportar y selecciona una app o carpeta de destino en tu dispositivo.',
  ),
  bkp207(
    code: 'BKP207',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Rollback en transacción de restauración de copia',
    title: 'La restauración se detuvo para proteger tus datos',
    message:
        'Ocurrió un problema al importar los registros. Tus datos actuales no se han modificado.',
    recovery:
        'Verifica que el archivo de copia esté íntegro y vuelve a intentarlo.',
  ),

  // --- 300: Sistema de Archivos, Selector Nativo y Avatar ---
  fil301(
    code: 'FIL301',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'Fallo o bloqueo al abrir FilePicker del sistema',
    title: 'No se pudo abrir el selector de archivos',
    message:
        'El explorador de archivos o galería de Android no respondió a tiempo.',
    recovery:
        'Cierra otras aplicaciones abiertas en segundo plano y vuelve a intentarlo.',
  ),
  fil302(
    code: 'FIL302',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'Ruta nula o lectura denegada sobre el archivo elegido',
    title: 'No se pudo leer el archivo elegido',
    message:
        'Es posible que el archivo esté en la nube sin descargar o que Android no haya concedido acceso.',
    recovery:
        'Guarda una copia del archivo en el almacenamiento interno del teléfono y selecciónala de nuevo.',
  ),
  fil303(
    code: 'FIL303',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Fallo al copiar imagen de avatar al directorio interno',
    title: 'No se pudo actualizar tu imagen de perfil',
    message:
        'Falló el guardado de la imagen seleccionada en el almacenamiento privado de la app.',
    recovery:
        'Prueba con otra imagen en formato JPG o PNG desde tu galería local.',
  ),

  // --- 400: Notificaciones, Zona Horaria y Alarmas ---
  ntf401(
    code: 'NTF401',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'Error inicializando plugin de notificaciones o zona horaria',
    title: 'No se pudieron preparar las alertas locales',
    message:
        'El servicio de notificaciones del dispositivo no respondió durante la configuración.',
    recovery:
        'Puedes seguir estudiando con normalidad; reinicia la aplicación si necesitas activar los avisos.',
  ),
  ntf402(
    code: 'NTF402',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'Permiso de notificaciones o alarmas rechazado por Android',
    title: 'Los avisos están desactivados en tu teléfono',
    message:
        'Android tiene bloqueadas las notificaciones para Have to Study.',
    recovery:
        'Actívalas en Ajustes del sistema → Aplicaciones → Have to Study → Notificaciones.',
  ),
  ntf403(
    code: 'NTF403',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'Excepción al programar o cancelar alarma local',
    title: 'No se pudo programar el recordatorio',
    message:
        'El sistema operativo rechazó el registro de la alerta en segundo plano.',
    recovery:
        'Tus datos se han guardado igualmente; edita la actividad más tarde si deseas reprogramar el aviso.',
  ),

  // --- 500: Temporizador Pomodoro, Cronómetro y Sesiones ---
  tmr501(
    code: 'TMR501',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Fallo al persistir o recuperar estado de Pomodoro',
    title: 'No se pudo actualizar el estado del temporizador',
    message:
        'Ocurrió un fallo al guardar el progreso del bloque de estudio activo.',
    recovery:
        'Pausa y reanuda el temporizador para sincronizarlo de nuevo.',
  ),
  tmr502(
    code: 'TMR502',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Fallo al insertar FocusSession o acreditar tiempo',
    title: 'No se pudo registrar la sesión completada',
    message:
        'El tiempo de estudio concluyó, pero falló su registro en el historial local.',
    recovery:
        'Pulsa Reintentar para guardar la sesión sin perder tu progreso.',
  ),

  // --- 600: Validación y Estado de Dominio ---
  val601(
    code: 'VAL601',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'ArgumentError / RangeError / fechas o límites inválidos',
    title: 'Revisa los datos introducidos',
    message:
        'Alguno de los valores o fechas está fuera del rango permitido.',
    recovery:
        'Comprueba las fechas de inicio, fin y objetivos antes de volver a guardar.',
  ),
  val602(
    code: 'VAL602',
    severity: AppErrorSeverity.warning,
    technicalSummary: 'StateError sobre entidad en estado no permitido',
    title: 'Esta acción ya no está disponible',
    message:
        'El estado de la asignatura o actividad cambió antes de completar la operación.',
    recovery:
        'Actualiza la pantalla y comprueba que la asignatura siga activa.',
  ),

  // --- 900: Interfaz, Canales Nativos e Inesperados ---
  ui901(
    code: 'UI901',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Excepción de renderizado o estado en widget Flutter',
    title: 'Ocurrió un problema al mostrar este apartado',
    message:
        'Un componente visual encontró un estado imprevisto, pero tus datos siguen intactos.',
    recovery:
        'Cierra este aviso o vuelve a entrar en la pantalla.',
  ),
  sys902(
    code: 'SYS902',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Excepción asíncrona no controlada en PlatformDispatcher',
    title: 'Una tarea interna no pudo completarse',
    message:
        'Se interrumpió una operación en segundo plano dentro de la aplicación.',
    recovery:
        'Verifica que tu último cambio aparezca guardado y repítelo si hace falta.',
  ),
  sys903(
    code: 'SYS903',
    severity: AppErrorSeverity.error,
    technicalSummary: 'PlatformException / MissingPluginException en canal nativo',
    title: 'Una función del sistema no respondió',
    message:
        'Falló temporalmente la comunicación con un servicio nativo de Android.',
    recovery:
        'Espera unos segundos y vuelve a intentarlo, o reinicia la aplicación.',
  ),
  sys999(
    code: 'SYS999',
    severity: AppErrorSeverity.error,
    technicalSummary: 'Excepción general no categorizada',
    title: 'No se pudo completar la acción',
    message:
        'Se produjo una condición imprevista al procesar tu solicitud.',
    recovery:
        'Inténtalo de nuevo. Si se repite, comparte el código inferior indicando qué estabas haciendo.',
  );

  final String code;
  final AppErrorSeverity severity;
  final String technicalSummary;
  final String title;
  final String message;
  final String recovery;

  const AppErrorCode({
    required this.code,
    required this.severity,
    required this.technicalSummary,
    required this.title,
    required this.message,
    required this.recovery,
  });

  static AppErrorCode fromCode(String? raw) {
    if (raw == null || raw.isEmpty) return AppErrorCode.sys999;
    for (final entry in AppErrorCode.values) {
      if (entry.code == raw) return entry;
    }
    return AppErrorCode.sys999;
  }

  ({String title, String message, String recovery}) localized(
    AppLocalizations l10n,
  ) {
    switch (this) {
      case AppErrorCode.db101:
        return (
          title: l10n.errDb101Title,
          message: l10n.errDb101Msg,
          recovery: l10n.errDb101Rec,
        );
      case AppErrorCode.db102:
        return (
          title: l10n.errDb102Title,
          message: l10n.errDb102Msg,
          recovery: l10n.errDb102Rec,
        );
      case AppErrorCode.db103:
        return (
          title: l10n.errDb103Title,
          message: l10n.errDb103Msg,
          recovery: l10n.errDb103Rec,
        );
      case AppErrorCode.db104:
        return (
          title: l10n.errDb104Title,
          message: l10n.errDb104Msg,
          recovery: l10n.errDb104Rec,
        );
      case AppErrorCode.db105:
        return (
          title: l10n.errDb105Title,
          message: l10n.errDb105Msg,
          recovery: l10n.errDb105Rec,
        );
      case AppErrorCode.bkp201:
        return (
          title: l10n.errBkp201Title,
          message: l10n.errBkp201Msg,
          recovery: l10n.errBkp201Rec,
        );
      case AppErrorCode.bkp202:
        return (
          title: l10n.errBkp202Title,
          message: l10n.errBkp202Msg,
          recovery: l10n.errBkp202Rec,
        );
      case AppErrorCode.bkp203:
        return (
          title: l10n.errBkp203Title,
          message: l10n.errBkp203Msg,
          recovery: l10n.errBkp203Rec,
        );
      case AppErrorCode.bkp204:
        return (
          title: l10n.errBkp204Title,
          message: l10n.errBkp204Msg,
          recovery: l10n.errBkp204Rec,
        );
      case AppErrorCode.bkp205:
        return (
          title: l10n.errBkp205Title,
          message: l10n.errBkp205Msg,
          recovery: l10n.errBkp205Rec,
        );
      case AppErrorCode.bkp206:
        return (
          title: l10n.errBkp206Title,
          message: l10n.errBkp206Msg,
          recovery: l10n.errBkp206Rec,
        );
      case AppErrorCode.bkp207:
        return (
          title: l10n.errBkp207Title,
          message: l10n.errBkp207Msg,
          recovery: l10n.errBkp207Rec,
        );
      case AppErrorCode.fil301:
        return (
          title: l10n.errFil301Title,
          message: l10n.errFil301Msg,
          recovery: l10n.errFil301Rec,
        );
      case AppErrorCode.fil302:
        return (
          title: l10n.errFil302Title,
          message: l10n.errFil302Msg,
          recovery: l10n.errFil302Rec,
        );
      case AppErrorCode.fil303:
        return (
          title: l10n.errFil303Title,
          message: l10n.errFil303Msg,
          recovery: l10n.errFil303Rec,
        );
      case AppErrorCode.ntf401:
        return (
          title: l10n.errNtf401Title,
          message: l10n.errNtf401Msg,
          recovery: l10n.errNtf401Rec,
        );
      case AppErrorCode.ntf402:
        return (
          title: l10n.errNtf402Title,
          message: l10n.errNtf402Msg,
          recovery: l10n.errNtf402Rec,
        );
      case AppErrorCode.ntf403:
        return (
          title: l10n.errNtf403Title,
          message: l10n.errNtf403Msg,
          recovery: l10n.errNtf403Rec,
        );
      case AppErrorCode.tmr501:
        return (
          title: l10n.errTmr501Title,
          message: l10n.errTmr501Msg,
          recovery: l10n.errTmr501Rec,
        );
      case AppErrorCode.tmr502:
        return (
          title: l10n.errTmr502Title,
          message: l10n.errTmr502Msg,
          recovery: l10n.errTmr502Rec,
        );
      case AppErrorCode.val601:
        return (
          title: l10n.errVal601Title,
          message: l10n.errVal601Msg,
          recovery: l10n.errVal601Rec,
        );
      case AppErrorCode.val602:
        return (
          title: l10n.errVal602Title,
          message: l10n.errVal602Msg,
          recovery: l10n.errVal602Rec,
        );
      case AppErrorCode.ui901:
        return (
          title: l10n.errUi901Title,
          message: l10n.errUi901Msg,
          recovery: l10n.errUi901Rec,
        );
      case AppErrorCode.sys902:
      case AppErrorCode.sys903:
      case AppErrorCode.sys999:
        return (
          title: l10n.errSys902Title,
          message: l10n.errSys902Msg,
          recovery: l10n.errSys902Rec,
        );
    }
  }
}

/// Interfaz común para excepciones tipadas de la aplicación.
abstract interface class AppCodedError {
  AppErrorCode get errorCode;
  AppErrorOrigin? get origin;
  Object? get cause;
}

/// Excepción estándar tipada con código del catálogo.
class AppException implements Exception, AppCodedError {
  @override
  final AppErrorCode errorCode;

  @override
  final AppErrorOrigin? origin;

  @override
  final Object? cause;

  final String? debugDetail;

  const AppException(
    this.errorCode, {
    this.origin,
    this.cause,
    this.debugDetail,
  });

  @override
  String toString() =>
      'AppException(${errorCode.code}: ${debugDetail ?? errorCode.technicalSummary})';
}

/// Subtipo de [FormatException] que conserva compatibilidad con contratos de parseo
/// (p. ej. validación de copias JSON) añadiendo el código exacto del catálogo.
class AppFormatException extends FormatException implements AppCodedError {
  @override
  final AppErrorCode errorCode;

  @override
  final AppErrorOrigin? origin;

  @override
  final Object? cause;

  const AppFormatException(
    this.errorCode,
    super.message, {
    this.origin,
    this.cause,
  });
}

/// Informe inmutable listo para mostrarse en [AppErrorModal] y registrarse localmente.
class AppErrorReport {
  final AppErrorCode errorCode;
  final AppErrorOrigin origin;

  /// Huella hexadecimal determinista de 4 caracteres basada en tipo de error y origen en código.
  final String signature;

  /// Nombre de la clase de excepción (sin datos personales del estudiante).
  final String exceptionType;

  /// Primer frame relevante del proyecto (`archivo.dart:línea`) o identificador compacto.
  final String location;

  /// Ruta activa cuando ocurrió el fallo (si se conoce).
  final String? route;

  final DateTime occurredAt;

  const AppErrorReport({
    required this.errorCode,
    required this.origin,
    required this.signature,
    required this.exceptionType,
    required this.location,
    required this.occurredAt,
    this.route,
  });

  /// Código completo auto-descriptivo para enviar al desarrollador:
  /// `HTS-<CÓDIGO>-<ORIGEN>-<FIRMA>` (ej. `HTS-BKP202-SET-4B9E`).
  String get fullCode => 'HTS-${errorCode.code}-${origin.tag}-$signature';

  /// Bloque compacto libre de datos personales, ideal para que el tester lo pegue
  /// junto con la explicación de lo que estaba haciendo.
  String toSupportSummary({
    String appVersion = '2.0.0+5',
    AppLocalizations? l10n,
  }) {
    final platform = kIsWeb ? 'web' : Platform.operatingSystem;
    final isoLocal = occurredAt.toLocal().toIso8601String().split('.').first;
    final categoryText = l10n != null
        ? errorCode.localized(l10n).title
        : errorCode.technicalSummary;
    final originText = l10n != null
        ? origin.localizedLabel(l10n)
        : origin.label;
    return [
      '${l10n?.errorSummaryCode ?? 'Code'}: $fullCode',
      '${l10n?.errorSummaryCategory ?? 'Category'}: ${errorCode.code} ($categoryText)',
      '${l10n?.errorSummaryModule ?? 'Module'}: ${origin.tag} ($originText${route != null ? ' · $route' : ''})',
      '${l10n?.errorSummaryException ?? 'Exception'}: $exceptionType',
      '${l10n?.errorSummaryLocation ?? 'Location'}: $location',
      '${l10n?.errorSummaryDate ?? 'Date'}: $isoLocal · App v$appVersion ($platform)',
    ].join('\n');
  }

  Map<String, dynamic> toJson() => {
        'errorCode': errorCode.code,
        'origin': origin.tag,
        'signature': signature,
        'exceptionType': exceptionType,
        'location': location,
        'route': route,
        'occurredAt': occurredAt.toIso8601String(),
      };

  factory AppErrorReport.fromJson(Map<String, dynamic> json) {
    return AppErrorReport(
      errorCode: AppErrorCode.fromCode(json['errorCode'] as String?),
      origin: AppErrorOrigin.fromTag(json['origin'] as String?),
      signature: (json['signature'] as String?) ?? '0000',
      exceptionType: (json['exceptionType'] as String?) ?? 'Exception',
      location: (json['location'] as String?) ?? 'unknown',
      route: json['route'] as String?,
      occurredAt: DateTime.tryParse((json['occurredAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

/// Motor de clasificación determinista y generación de códigos `HTS-*`.
class AppErrorCatalog {
  AppErrorCatalog._();

  static AppErrorReport classify(
    Object error,
    StackTrace? stackTrace, {
    AppErrorOrigin? origin,
    AppErrorCode? fallbackCode,
    String? route,
    DateTime? timestamp,
  }) {
    final location = extractTopProjectFrame(stackTrace);
    final resolvedOrigin = origin ??
        (error is AppCodedError && error.origin != null
            ? error.origin!
            : _inferOriginFromLocation(location, route));

    final resolvedCode = _resolveCode(
      error,
      location: location,
      origin: resolvedOrigin,
      fallbackCode: fallbackCode,
    );

    final unwrapped = (error is AppCodedError && error.cause != null)
        ? error.cause!
        : error;
    final exceptionType = unwrapped.runtimeType.toString();

    final signature = computeSignature16Hex(
      '${resolvedCode.code}|${resolvedOrigin.tag}|$exceptionType|$location',
    );

    return AppErrorReport(
      errorCode: resolvedCode,
      origin: resolvedOrigin,
      signature: signature,
      exceptionType: exceptionType,
      location: location,
      route: route,
      occurredAt: timestamp ?? DateTime.now(),
    );
  }

  static AppErrorCode _resolveCode(
    Object error, {
    required String location,
    required AppErrorOrigin origin,
    AppErrorCode? fallbackCode,
  }) {
    if (error is AppCodedError) {
      return error.errorCode;
    }

    final rawType = error.runtimeType.toString().toLowerCase();
    final rawMsg = error.toString().toLowerCase();
    final locLower = location.toLowerCase();

    // 1. Excepciones de formato / JSON
    if (error is FormatException) {
      if (rawMsg.contains('versión de copia de seguridad no soportada')) {
        return AppErrorCode.bkp203;
      }
      if (rawMsg.contains('no corresponde a una copia') ||
          rawMsg.contains('debe ser una lista') ||
          rawMsg.contains('elemento corrupto')) {
        return AppErrorCode.bkp202;
      }
      if (origin == AppErrorOrigin.settings ||
          locLower.contains('backup_service')) {
        return AppErrorCode.bkp201;
      }
      return fallbackCode ?? AppErrorCode.val601;
    }

    // 2. Errores de SQLite / Drift
    if (rawType.contains('sqlite') ||
        rawType.contains('drift') ||
        rawMsg.contains('sqliteexception') ||
        locLower.contains('_dao.dart') ||
        locLower.contains('app_database.dart')) {
      if (rawMsg.contains('foreign key') ||
          rawMsg.contains('unique constraint') ||
          rawMsg.contains('constraint failed')) {
        return AppErrorCode.db102;
      }
      if (rawMsg.contains('disk full') ||
          rawMsg.contains('database is locked') ||
          rawMsg.contains('readonly') ||
          rawMsg.contains('ioerr')) {
        return AppErrorCode.db103;
      }
      if (locLower.contains('openconnection') || rawMsg.contains('migration')) {
        return AppErrorCode.db101;
      }
      return fallbackCode ?? AppErrorCode.db104;
    }

    // 3. Sistema de archivos local
    if (error is FileSystemException) {
      if (locLower.contains('backup_service')) {
        return rawMsg.contains('cannot open') || rawMsg.contains('not found')
            ? AppErrorCode.bkp204
            : AppErrorCode.bkp205;
      }
      if (origin == AppErrorOrigin.profile || locLower.contains('profile')) {
        return AppErrorCode.fil303;
      }
      return fallbackCode ?? AppErrorCode.fil302;
    }

    // 4. Canales de plataforma nativos (FilePicker, Notifications, SharePlus)
    if (error is PlatformException || error is MissingPluginException) {
      final codeStr =
          error is PlatformException ? error.code.toLowerCase() : '';
      if (locLower.contains('notification') ||
          codeStr.contains('alarm') ||
          codeStr.contains('notification')) {
        return codeStr.contains('permission') || codeStr.contains('denied')
            ? AppErrorCode.ntf402
            : AppErrorCode.ntf403;
      }
      if (locLower.contains('file_picker') || codeStr.contains('file_picker')) {
        return AppErrorCode.fil301;
      }
      if (locLower.contains('share') || codeStr.contains('share')) {
        return AppErrorCode.bkp206;
      }
      return fallbackCode ?? AppErrorCode.sys903;
    }

    // 5. Errores de validación y estado de dominio
    if (error is ArgumentError || error is RangeError) {
      return AppErrorCode.val601;
    }
    if (error is StateError) {
      return AppErrorCode.val602;
    }

    // 6. Errores del framework visual Flutter
    if (error is FlutterError || rawType.contains('fluttererror')) {
      return AppErrorCode.ui901;
    }

    // 7. Heurística por mensajes conocidos de servicios internos
    if (rawMsg.contains('no se encontró archivo de copia de seguridad local')) {
      return AppErrorCode.bkp204;
    }
    if (rawMsg.contains('no se pudo acceder a la ruta del archivo')) {
      return AppErrorCode.fil302;
    }

    return fallbackCode ?? AppErrorCode.sys999;
  }

  static AppErrorOrigin _inferOriginFromLocation(
    String location,
    String? route,
  ) {
    if (route != null && route.isNotEmpty) {
      final byRoute = AppErrorOrigin.fromRoute(route);
      if (byRoute != AppErrorOrigin.app) return byRoute;
    }
    final loc = location.toLowerCase();
    if (loc.contains('database') || loc.contains('_dao')) {
      return AppErrorOrigin.database;
    }
    if (loc.contains('backup_service') || loc.contains('settings')) {
      return AppErrorOrigin.settings;
    }
    if (loc.contains('active_session')) return AppErrorOrigin.activeSession;
    if (loc.contains('pomodoro')) return AppErrorOrigin.pomodoro;
    if (loc.contains('subject') || loc.contains('studies') || loc.contains('course_closure')) {
      return AppErrorOrigin.subjects;
    }
    if (loc.contains('event')) return AppErrorOrigin.events;
    if (loc.contains('calendar')) return AppErrorOrigin.calendar;
    if (loc.contains('statistic')) return AppErrorOrigin.statistics;
    if (loc.contains('profile') || loc.contains('avatar')) {
      return AppErrorOrigin.profile;
    }
    if (loc.contains('onboarding')) return AppErrorOrigin.onboarding;
    return AppErrorOrigin.app;
  }

  /// Extrae el primer frame perteneciente a `package:have_to_study/` en formato `archivo.dart:línea`
  /// (excluyendo el propio sistema de errores) para que la firma apunte al punto real del fallo.
  static String extractTopProjectFrame(StackTrace? stackTrace) {
    if (stackTrace == null) return 'runtime';
    final lines = stackTrace.toString().split('\n');
    final projectRegex = RegExp(
      r'package:have_to_study/(?:.+/)?([a-zA-Z0-9_]+\.dart):(\d+)',
    );

    for (final line in lines) {
      if (line.contains('app_error_models.dart') ||
          line.contains('error_reporter_service.dart') ||
          line.contains('app_error_modal.dart')) {
        continue;
      }
      final match = projectRegex.firstMatch(line);
      if (match != null) {
        return '${match.group(1)}:${match.group(2)}';
      }
    }

    // Fallback para builds ofuscados / frames externos
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty) {
        return trimmed.length > 42 ? trimmed.substring(0, 42) : trimmed;
      }
    }
    return 'runtime';
  }

  /// Hash FNV-1a de 32 bits plegado con XOR a 16 bits (4 dígitos hexadecimales en mayúsculas).
  static String computeSignature16Hex(String input) {
    int hash = 0x811C9DC5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    final folded16 = ((hash >> 16) ^ (hash & 0xFFFF)) & 0xFFFF;
    return folded16.toRadixString(16).toUpperCase().padLeft(4, '0');
  }
}
