// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Have to Study';

  @override
  String get appTitleLower => 'Have to study';

  @override
  String get navPomodoro => 'Pomodoro';

  @override
  String get navStudies => 'Estudios';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navStatistics => 'Estadísticas';

  @override
  String get commonBack => 'Volver';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonConfirm => 'Confirmar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonSaveChanges => 'Guardar cambios';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonGotIt => 'Entendido';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get commonChange => 'Cambiar';

  @override
  String get commonCreate => 'Crear';

  @override
  String get commonAdd => 'Añadir';

  @override
  String get commonSettings => 'Ajustes';

  @override
  String get commonLater => 'Más tarde';

  @override
  String get commonGeneral => 'General';

  @override
  String get commonGeneralSubject => 'Materia general';

  @override
  String commonMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get commonToday => 'Hoy';

  @override
  String get commonTomorrow => 'Mañana';

  @override
  String get commonYesterday => 'Ayer';

  @override
  String commonInDays(int count) {
    return 'En $count días';
  }

  @override
  String commonDaysAgo(int count) {
    return 'Hace $count días';
  }

  @override
  String get commonNever => 'Nunca';

  @override
  String get commonAllDay => 'Todo el día';

  @override
  String get commonPriority => 'Prioritaria';

  @override
  String get commonPriorityActivity => 'Actividad prioritaria';

  @override
  String get pickerSelectDate => 'SELECCIONAR FECHA';

  @override
  String get pickerSelectTime => 'SELECCIONAR HORA';

  @override
  String get pickerAccept => 'ACEPTAR';

  @override
  String get pickerCancel => 'CANCELAR';

  @override
  String get pickerSet => 'ESTABLECER';

  @override
  String get pickerDateHint => 'dd/mm/aaaa';

  @override
  String get pickerDateLabel => 'Fecha';

  @override
  String get pickerStartDateLabel => 'Fecha de inicio';

  @override
  String get pickerEndDateLabel => 'Fecha de fin';

  @override
  String get pickerStartDateTitle => 'FECHA DE INICIO';

  @override
  String get pickerEndDateTitle => 'FECHA DE FINALIZACIÓN';

  @override
  String get pickerNextTermTitle => 'PERIODO DEL PRÓXIMO CURSO';

  @override
  String get pickerHourLabel => 'Hora';

  @override
  String get pickerMinuteLabel => 'Minuto';

  @override
  String get pickerInvalidFormat => 'Formato de fecha no válido (dd/mm/aaaa)';

  @override
  String get pickerOutOfRange => 'Fecha fuera del rango permitido';

  @override
  String get pickerInvalidRange => 'El rango de fechas no es válido';

  @override
  String get pickerInvalidTime => 'Introduce una hora válida';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeAuto => 'Auto';

  @override
  String get langSystem => 'Sistema';

  @override
  String get langEnglish => 'English';

  @override
  String get langSpanish => 'Español';

  @override
  String get phaseFocusUpper => 'FASE: CONCENTRACIÓN';

  @override
  String get phaseShortBreakUpper => 'DESCANSO CORTO';

  @override
  String get phaseLongBreakUpper => 'DESCANSO LARGO';

  @override
  String get eventTypeExam => 'Examen';

  @override
  String get eventTypeAssignment => 'Entregable';

  @override
  String get eventTypeActivity => 'Deberes';

  @override
  String get eventTypeExamUpper => 'EXAMEN';

  @override
  String get eventTypeAssignmentUpper => 'ENTREGABLE';

  @override
  String get eventTypeActivityUpper => 'DEBERES';

  @override
  String get splashTagline =>
      'Organiza tus asignaturas, entregas y sesiones de enfoque';

  @override
  String get onboardingStep1Title => 'Paso 1 de 3 · Tu perfil';

  @override
  String get onboardingStep2Title => 'Paso 2 de 3 · Tus asignaturas';

  @override
  String get onboardingStep3Title => 'Paso 3 de 3 · Preferencias';

  @override
  String get onboardingPreviousStep => 'Paso anterior';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingWelcomeTitle => '¡Te damos la bienvenida!';

  @override
  String get onboardingWelcomeSubtitle =>
      'Organiza tus asignaturas, entregas y bloques de estudio de forma 100% privada en tu dispositivo.';

  @override
  String get onboardingNameLabel => 'Tu nombre o apodo';

  @override
  String get onboardingNameHint => 'Ej. Alejandro, Lucía, David...';

  @override
  String get onboardingDegreeLabel => 'Carrera o curso (opcional)';

  @override
  String get onboardingDegreeHint =>
      'Ej. Grado en Informática, Bachillerato...';

  @override
  String get onboardingContinueSubjects => 'Continuar con mis asignaturas';

  @override
  String get onboardingSubjectsTitle => 'Tus asignaturas';

  @override
  String get onboardingSubjectsSubtitle =>
      'Selecciona tus materias actuales con un toque o escribe las tuyas abajo:';

  @override
  String get onboardingAddSubjectHint => 'Añadir otra asignatura...';

  @override
  String get onboardingAddSubjectTooltip => 'Añadir asignatura';

  @override
  String get onboardingSelectedTitle => 'Seleccionadas';

  @override
  String onboardingStartWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'asignaturas',
      one: 'asignatura',
    );
    return 'Comenzar con $count $_temp0';
  }

  @override
  String get onboardingStartStudying => 'Comenzar a estudiar';

  @override
  String get onboardingAddMoreLater => 'Agregar más asignaturas después';

  @override
  String get onboardingContinueSettings => 'Continuar a preferencias';

  @override
  String get onboardingSettingsTitle => 'Personaliza tu experiencia';

  @override
  String get onboardingSettingsSubtitle =>
      'Ajusta cómo quieres que funcione la app. Ya tienes valores recomendados por defecto.';

  @override
  String get onboardingSettingsLaterNote =>
      'Todos estos ajustes se pueden cambiar en cualquier momento desde Ajustes.';

  @override
  String get onboardingDailyGoalTitle => 'Meta diaria de estudio';

  @override
  String get onboardingDailyGoalDesc =>
      'Tu objetivo de horas de estudio al día para seguir tu progreso y estadísticas.';

  @override
  String get onboardingAutoStartFocusTitle =>
      'Iniciar Pomodoros automáticamente';

  @override
  String get onboardingAutoStartFocusDesc =>
      'Empieza la siguiente sesión de estudio automáticamente al terminar un descanso.';

  @override
  String get onboardingAutoStartBreaksTitle =>
      'Iniciar descansos automáticamente';

  @override
  String get onboardingAutoStartBreaksDesc =>
      'Empieza tu descanso corto o largo automáticamente al terminar un bloque de estudio.';

  @override
  String get onboardingUnattendedTitle => 'Avisos de asignaturas desatendidas';

  @override
  String get onboardingUnattendedDesc =>
      'Te avisa si llevas varios días sin estudiar una asignatura activa.';

  @override
  String get onboardingBackupFreqTitle => 'Frecuencia de copias de seguridad';

  @override
  String get onboardingBackupFreqDesc =>
      'Cada cuántos días se crea una copia local automática. Se guardan hasta 5 y ocupan muy poco espacio.';

  @override
  String onboardingBackupDaysValue(int days) {
    return 'Cada $days d';
  }

  @override
  String get onboardingThemeTitle => 'Tema de la app';

  @override
  String get onboardingThemeDesc =>
      'Elige entre modo claro, oscuro o seguir la apariencia del sistema.';

  @override
  String get presetMath => 'Matemáticas';

  @override
  String get presetPhysics => 'Física';

  @override
  String get presetProgramming => 'Programación';

  @override
  String get presetHistory => 'Historia';

  @override
  String get presetChemistry => 'Química';

  @override
  String get presetLanguages => 'Idiomas';

  @override
  String get presetEconomics => 'Economía';

  @override
  String get presetLaw => 'Derecho';

  @override
  String get presetBiology => 'Biología';

  @override
  String get presetDesign => 'Diseño';

  @override
  String get homeSubtitle => 'Panel principal';

  @override
  String get homeStopwatchRunning => 'CRONÓMETRO EN MARCHA';

  @override
  String get homePausedUnbounded => 'EN PAUSA · SIN LÍMITES';

  @override
  String get homeUnboundedLabel => 'SIN LÍMITES';

  @override
  String get homePausedLabel => 'EN PAUSA';

  @override
  String get homeReadyToStart => 'LISTO PARA INICIAR';

  @override
  String homeUnboundedPomosSuffix(int count) {
    return '· $count pomos';
  }

  @override
  String get homeLongBreakSuffix => '· Descanso largo';

  @override
  String homeCycleSuffix(int current, int total) {
    return '· Ciclo $current/$total';
  }

  @override
  String get homeFreeStudySession => 'Sesión libre de estudio';

  @override
  String get homeRunningTapToOpen => 'En marcha · Toca para abrir';

  @override
  String get homePausedTapToOpen => 'En pausa · Toca para abrir';

  @override
  String get homeTapForFullscreen => 'Toca para pantalla completa';

  @override
  String get homePauseTimer => 'Pausar temporizador';

  @override
  String get homeResumeTimer => 'Reanudar temporizador';

  @override
  String get homeStartStopwatch => 'Iniciar cronómetro';

  @override
  String get homeStartFocus => 'Iniciar enfoque';

  @override
  String get homeStartBreak => 'Iniciar descanso';

  @override
  String get homeActionPause => 'Pausar';

  @override
  String get homeActionResume => 'Reanudar';

  @override
  String get homeActionStart => 'Iniciar';

  @override
  String get homeActionBreak => 'Descansar';

  @override
  String get homeUpcomingActivities => 'Próximas actividades';

  @override
  String get homeAllCaughtUpTitle => '¡Estás al día!';

  @override
  String get homeAllCaughtUpDesc =>
      'No tienes entregas ni exámenes pendientes por ahora.';

  @override
  String get homeCreateActivity => 'Crear actividad';

  @override
  String homeShowMoreRemaining(int count) {
    return 'Ver más ($count restantes)';
  }

  @override
  String get homeShowLess => 'Mostrar menos';

  @override
  String homeMarkCompletedLabel(String title) {
    return 'Marcar \"$title\" como completada';
  }

  @override
  String get homeCompleteActivityTooltip => 'Completar actividad';

  @override
  String homePrepPercent(int percent) {
    return '· Preparación: $percent%';
  }

  @override
  String homeGoalDuration(String duration) {
    return '· Meta: $duration';
  }

  @override
  String homeStudyWithPomodoroTooltip(String title) {
    return 'Estudiar \"$title\" con Pomodoro';
  }

  @override
  String get homeTodayProgress => 'Avance de hoy';

  @override
  String get homeDailyGoalTitle => 'META DIARIA';

  @override
  String get homeNoProgressToday => 'Aún sin avance hoy';

  @override
  String get homeDailyGoalCompleted => '¡Meta diaria completada!';

  @override
  String homeVeryCloseRemaining(int percent) {
    return 'Muy cerca · Falta un $percent%';
  }

  @override
  String homeRemainingToday(int percent) {
    return 'Te falta un $percent% para hoy';
  }

  @override
  String get homeRelativePaceTitle => 'RITMO RELATIVO';

  @override
  String get homeNoActivityTodayYesterday => 'Sin actividad hoy ni ayer';

  @override
  String get homeMoreActiveThanYesterday => 'Más activo que ayer';

  @override
  String get homeReadyToMatchYesterday => 'Listo para igualar a ayer';

  @override
  String get homeAboutSameYesterday => '≈ Igual';

  @override
  String get homeAlmostSameYesterday => 'Casi lo mismo que ayer';

  @override
  String homeMoreThanYesterday(int percent) {
    return 'Un $percent% más que ayer';
  }

  @override
  String homeLessThanYesterday(int percent) {
    return 'Un $percent% menos que ayer';
  }

  @override
  String get homeTodayActivity => 'Actividad de hoy';

  @override
  String get homeBlocksTodayTitle => 'BLOQUES HOY';

  @override
  String homeBlocksValue(int count) {
    return '$count bloques';
  }

  @override
  String get homeBlockSingular => 'bloque';

  @override
  String get homeBlockPlural => 'bloques';

  @override
  String homePercentOfDailyGoal(int percent) {
    return '$percent% de tu meta diaria';
  }

  @override
  String get homeTimeTodayTitle => 'TIEMPO DE HOY';

  @override
  String get homeFocusedTime => 'Tiempo concentrado';

  @override
  String get homeNoSessionsToday => 'Sin sesiones hoy';

  @override
  String get homeCompletedToday => 'Completadas hoy';

  @override
  String homeCompletedAtTime(String time) {
    return 'Completada a las $time';
  }

  @override
  String get homeStopAlarmBtn => 'Detener alarma';

  @override
  String get sessionTitle => 'Sesión de enfoque';

  @override
  String sessionLongBreakAfterCycles(int cycles) {
    return 'Descanso largo tras $cycles ciclos';
  }

  @override
  String sessionShortBreakAfterCycle(int cycle) {
    return 'Descanso corto tras ciclo $cycle';
  }

  @override
  String sessionCycleOf(int current, int total) {
    return 'Ciclo $current de $total';
  }

  @override
  String get sessionStartFocus => 'Iniciar concentración';

  @override
  String get sessionStartBreak => 'Iniciar descanso';

  @override
  String get sessionChangeActivityTooltip => 'Cambiar actividad';

  @override
  String get sessionQuickSettingsTooltip => 'Ajustes rápidos del temporizador';

  @override
  String get sessionModePomodoro => 'Pomodoro';

  @override
  String get sessionModeUnbounded => 'Sin límites';

  @override
  String get sessionActiveFocusPill => 'EN CONCENTRACIÓN ACTIVA';

  @override
  String get sessionTimerPausedPill => 'TEMPORIZADOR EN PAUSA';

  @override
  String get sessionReset => 'Reiniciar';

  @override
  String get sessionGoToBreak => 'Ir a descanso';

  @override
  String get sessionGoToFocus => 'Ir a enfoque';

  @override
  String get sessionFinishAndExit => 'Terminar y salir';

  @override
  String get sessionCancelDialogTitle => '¿Terminar sesión de estudio?';

  @override
  String get sessionCancelDialogBody =>
      'Si has estudiado al menos 1 minuto, el tiempo transcurrido se guardará en tus estadísticas antes de cerrar.';

  @override
  String get sessionContinueSession => 'Continuar sesión';

  @override
  String get sessionCancelSessionBtn => 'Cancelar sesión';

  @override
  String get sessionUnboundedFinishDialogTitle =>
      '¿Terminar sesión sin límites?';

  @override
  String get sessionUnboundedFinishBodySaveable =>
      'Elige si quieres guardar el tiempo estudiado en tus estadísticas o descartar esta sesión.';

  @override
  String get sessionUnboundedFinishBodyUnderMin =>
      'Las sesiones de menos de 1 minuto no se pueden registrar en tus estadísticas. Puedes descartar la sesión o continuar estudiando.';

  @override
  String get sessionUnboundedElapsedLabel => 'Tiempo transcurrido';

  @override
  String get sessionUnboundedSaveAndExitBtn => 'Guardar y salir';

  @override
  String get sessionUnboundedDiscardBtn => 'Descartar sesión';

  @override
  String sessionPomodoroFinishBodyBreak(int nextCycle, int totalCycles) {
    return 'Estás en un descanso. Si terminas ahora, finalizará el descanso y quedará listo el Ciclo $nextCycle de $totalCycles en modo enfoque.';
  }

  @override
  String get sessionBreakFinishDialogTitle => '¿Terminar descanso y salir?';

  @override
  String sessionBreakRemainingLabel(String time) {
    return 'Quedan $time';
  }

  @override
  String get sessionBreakEndAndExitBtn => 'Terminar descanso y salir';

  @override
  String get sessionBreakContinueBtn => 'Continuar descanso';

  @override
  String sessionBreakNextCycleChip(int nextCycle, int totalCycles) {
    return 'Siguiente: Ciclo $nextCycle de $totalCycles';
  }

  @override
  String get sessionStopwatchRunningPill => 'CRONÓMETRO EN MARCHA';

  @override
  String get sessionStopwatchPausedPill => 'CRONÓMETRO EN PAUSA';

  @override
  String get sessionUnboundedPill => 'SESIÓN SIN LÍMITES';

  @override
  String sessionPomosEach(int count, int mins) {
    return '$count pomodoros (~${mins}m c/u)';
  }

  @override
  String get sessionSaveSession => 'Guardar sesión';

  @override
  String get sessionMinOneMinute =>
      'La sesión debe durar al menos 1 minuto para registrarse.';

  @override
  String sessionSavedSummary(int minutes, int pomodoros) {
    return 'Sesión guardada: $minutes min ($pomodoros pomodoros)';
  }

  @override
  String get sessionGeneralFree => 'Sesión libre general';

  @override
  String sessionDueDatePrefix(String date) {
    return 'Fecha límite: $date';
  }

  @override
  String get sessionNoSpecificTask =>
      'Estudio general sin entrega específica vinculada';

  @override
  String timerSemanticLabel(String phase, String time, String subtitle) {
    return 'Temporizador $phase: $time$subtitle';
  }

  @override
  String get historyTitle => 'Historial de sesiones';

  @override
  String historyBlocksSummary(int count, String duration) {
    return '$count bloques · $duration';
  }

  @override
  String historyFilterToday(int count) {
    return 'Hoy ($count)';
  }

  @override
  String historyFilterAll(int count) {
    return 'Todos ($count)';
  }

  @override
  String get historyEmptyToday => 'Aún no hay sesiones registradas hoy';

  @override
  String get historyEmptyAll => 'Tu historial de sesiones está vacío';

  @override
  String get historyEmptySubtitle =>
      'Cada bloque completado aparecerá aquí para editarlo o consultarlo.';

  @override
  String get historyFreeSubject => 'Sesión libre';

  @override
  String get historyDeleteDialogTitle => '¿Eliminar sesión registrada?';

  @override
  String historyDeleteDialogBody(String duration, String subject) {
    return 'Se eliminará este bloque de $duration ($subject) y su duración se descontará de tus estadísticas.';
  }

  @override
  String get historyDeletedSnackbar => 'Sesión eliminada del historial';

  @override
  String get historyEditTooltip => 'Editar sesión';

  @override
  String get historyDeleteTooltip => 'Eliminar sesión';

  @override
  String historyViewAllBtn(int count) {
    return 'Ver todas ($count)';
  }

  @override
  String get historyShowLessBtn => 'Mostrar menos';

  @override
  String get historyFilterAllSubjects => 'Todas las asignaturas';

  @override
  String get historyNoSubjectFilterResults =>
      'Aún no hay sesiones registradas para esta asignatura.';

  @override
  String historyPausedDuration(String duration) {
    return '$duration en pausa';
  }

  @override
  String get editSessionTitle => 'Editar sesión';

  @override
  String get editSessionDurationLabel => 'Duración de la sesión';

  @override
  String get editSessionMinutesSuffix => 'minutos';

  @override
  String get editSessionSubjectLabel => 'Asignatura';

  @override
  String get editSessionGeneralNone => 'General / Sin asignatura';

  @override
  String get editSessionActivityLabel => 'Actividad vinculada';

  @override
  String get editSessionFreeNoActivity =>
      'Sesión libre (sin actividad específica)';

  @override
  String get editSessionCompletedAtLabel => 'Fecha y hora de finalización';

  @override
  String get editSessionStartAtLabel => 'Fecha y hora de inicio';

  @override
  String get editSessionDateLabel => 'Fecha';

  @override
  String get editSessionTimeLabel => 'Hora de inicio y fin';

  @override
  String get editSessionSplitDatesTooltip =>
      'Usar fechas distintas de inicio y fin';

  @override
  String get editSessionMergeDatesTooltip =>
      'Usar la misma fecha para inicio y fin';

  @override
  String get editSessionSplitDatesBtn => 'Días distintos';

  @override
  String get editSessionMergeDatesBtn => 'Mismo día';

  @override
  String get editSessionEndTimeLabel => 'Hora de fin';

  @override
  String editSessionTimePreview(String range) {
    return 'Horario: $range';
  }

  @override
  String get editSessionInvalidDuration =>
      'Por favor introduce una duración válida en minutos.';

  @override
  String get editSessionSaved => 'Sesión actualizada correctamente.';

  @override
  String get quickSettingsTitle => 'Ajustes de Pomodoro';

  @override
  String get quickSettingsSubtitle => 'Duración de bloques, descansos y ciclos';

  @override
  String get quickSettingsFocusTitle => 'Sesión de estudio';

  @override
  String get quickSettingsFocusSub => 'Bloque de concentración';

  @override
  String get quickSettingsShortBreakTitle => 'Descanso corto';

  @override
  String get quickSettingsShortBreakSub => 'Pausa breve entre bloques';

  @override
  String get quickSettingsLongBreakTitle => 'Descanso largo';

  @override
  String get quickSettingsLongBreakSub => 'Recuperación tras una ronda';

  @override
  String get quickSettingsCyclesTitle => 'Ciclos por ronda';

  @override
  String get quickSettingsCyclesSub => 'Bloques antes del descanso largo';

  @override
  String get quickSettingsAutoBreaksTitle =>
      'Iniciar descansos automáticamente';

  @override
  String get quickSettingsAutoBreaksSub =>
      'Pasa a descanso al terminar el bloque';

  @override
  String get quickSettingsAutoFocusTitle => 'Iniciar estudio automáticamente';

  @override
  String get quickSettingsAutoFocusSub =>
      'Arranca el siguiente ciclo tras el descanso';

  @override
  String get quickSettingsKeepAwakeTitle => 'Mantener pantalla encendida';

  @override
  String get quickSettingsKeepAwakeSub =>
      'Evita el bloqueo mientras el reloj corre';

  @override
  String get selectActivityTitle => 'Cambiar actividad';

  @override
  String get selectActivityMidSessionHint =>
      'El tiempo acumulado se guardará en la actividad actual y continuarás con los minutos restantes.';

  @override
  String get selectActivityIdleHint =>
      'Vincula tu sesión a una entrega concreta o estudia libremente por asignatura.';

  @override
  String get selectActivityNewActivity => 'Nueva actividad';

  @override
  String get selectActivityFreeGeneral =>
      'Sesión libre general (sin asignatura)';

  @override
  String get selectActivityNoSubjectsTitle => 'No tienes asignaturas aún';

  @override
  String get selectActivityNoSubjectsDesc =>
      'Crea una asignatura para organizar tus bloques de estudio por materia.';

  @override
  String get selectActivityCreateSubject => 'Crear asignatura';

  @override
  String selectActivityUpcomingStarts(String date) {
    return 'Próximo curso · Inicia el $date';
  }

  @override
  String selectActivityPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pendientes',
      one: 'pendiente',
    );
    return '$count $_temp0';
  }

  @override
  String get selectActivityNoPending => 'Sin pendientes';

  @override
  String selectActivityContinuingIn(String title) {
    return 'Continuando en: $title';
  }

  @override
  String selectActivityCreatedLinked(String title) {
    return 'Actividad creada y vinculada: $title';
  }

  @override
  String selectActivityFreeSubject(String subject) {
    return 'Estudio libre en $subject';
  }

  @override
  String get selectActivityGeneralOption => 'General sin entrega específica';

  @override
  String get selectActivitySearchHint => 'Buscar actividad o asignatura...';

  @override
  String get selectActivityFilterAll => 'Todas';

  @override
  String get selectActivityFilterPending => 'Pendientes';

  @override
  String get selectActivityFilterGeneral => 'Estudio libre';

  @override
  String get selectActivitySectionDueSoon => 'Próximas entregas';

  @override
  String get selectActivitySectionSubjects => 'Por asignatura';

  @override
  String get selectActivitySectionActivities => 'Actividades pendientes';

  @override
  String get selectActivityStudySubjectBtn => 'Pulsa aquí para estudio libre';

  @override
  String get selectActivityOverdueShort => 'Vencida';

  @override
  String get selectActivityNoSearchResultsTitle => 'Sin coincidencias';

  @override
  String get selectActivityNoSearchResultsDesc =>
      'Prueba con otro término de búsqueda o limpia el filtro.';

  @override
  String selectActivityProgressSummary(String studied, String target) {
    return '$studied / $target';
  }

  @override
  String selectActivityDedicatedSummary(String studied) {
    return '$studied dedicados';
  }

  @override
  String get studiesNewSubject => 'Nueva asignatura';

  @override
  String get studiesNewActivity => 'Nueva actividad';

  @override
  String studiesActiveSubjectsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'materias activas',
      one: 'materia activa',
    );
    return '$count $_temp0';
  }

  @override
  String studiesPendingActivitiesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'actividades pendientes',
      one: 'actividad pendiente',
    );
    return '$count $_temp0';
  }

  @override
  String get studiesTabSubjects => 'Asignaturas';

  @override
  String get studiesTabActivities => 'Actividades';

  @override
  String get studiesSearchSubjectsHint => 'Buscar por nombre o código...';

  @override
  String get studiesSearchEventsHint => 'Buscar examen, proyecto o deberes...';

  @override
  String get studiesClearSearch => 'Limpiar búsqueda';

  @override
  String studiesFilterAllSubjects(int count) {
    return 'Todas ($count)';
  }

  @override
  String studiesFilterActive(int count) {
    return 'Activas ($count)';
  }

  @override
  String studiesFilterWithEvents(int count) {
    return 'Con entregas ($count)';
  }

  @override
  String studiesFilterUpcoming(int count) {
    return 'Pendientes de empezar ($count)';
  }

  @override
  String studiesFilterExpired(int count) {
    return 'Finalizadas sin resolver ($count)';
  }

  @override
  String studiesFilterPassed(int count) {
    return 'Aprobadas ($count)';
  }

  @override
  String studiesFilterArchived(int count) {
    return 'Inactivas ($count)';
  }

  @override
  String studiesFilterAllEvents(int count) {
    return 'Todos ($count)';
  }

  @override
  String studiesFilterExams(int count) {
    return 'Exámenes ($count)';
  }

  @override
  String studiesFilterAssignments(int count) {
    return 'Entregables ($count)';
  }

  @override
  String studiesFilterHomework(int count) {
    return 'Deberes ($count)';
  }

  @override
  String get studiesEmptyTitle => 'Aún no tienes asignaturas';

  @override
  String get studiesEmptyDesc =>
      'Añade tus materias del periodo para organizar tus entregas y medir tu constancia semanal.';

  @override
  String get studiesCreateFirstSubject => 'Crear primera asignatura';

  @override
  String get studiesNoFilterResultsTitle => 'Sin resultados para este filtro';

  @override
  String studiesNoSearchMatchDesc(String query) {
    return 'No encontramos asignaturas que coincidan con \"$query\".';
  }

  @override
  String get studiesNoCategoryItemsDesc =>
      'No hay asignaturas en esta categoría ahora mismo.';

  @override
  String get studiesShowAllActive => 'Mostrar todas las activas';

  @override
  String get studiesNoSearchActiveTitle => 'Sin coincidencias en activas';

  @override
  String get studiesNoActiveTitle => 'No tienes asignaturas activas';

  @override
  String get studiesNoSearchActiveDesc =>
      'Prueba con otro término o limpia el buscador.';

  @override
  String get studiesNoActiveDesc =>
      'Crea una nueva asignatura para este periodo o reactiva alguna de las secciones inferiores.';

  @override
  String get studiesSectionActive => 'Activas';

  @override
  String get studiesSectionExpired => 'Finalizadas sin resolver';

  @override
  String get studiesSectionPaused => 'Inactivas';

  @override
  String get studiesSectionPassed => 'Aprobadas';

  @override
  String get studiesSectionUpcoming => 'Pendientes de empezar';

  @override
  String get studiesNoPaused => 'No hay asignaturas en pausa.';

  @override
  String get studiesNoPassed =>
      'Aún no has marcado asignaturas como aprobadas.';

  @override
  String studiesEndedOn(String date) {
    return 'Finalizó el $date';
  }

  @override
  String get studiesPeriodEnded => 'Periodo concluido';

  @override
  String get studiesResolve => 'Resolver';

  @override
  String get studiesResolveCourse => 'Resolver curso';

  @override
  String get studiesReactivate => 'Reactivar';

  @override
  String studiesReactivatedSnackbar(String name) {
    return '$name reactivada';
  }

  @override
  String studiesReactivatedActiveSnackbar(String name) {
    return '$name reactivada en curso activo';
  }

  @override
  String studiesWeeklyGoalLine(String done, String target) {
    return 'Meta semanal: $done / $target';
  }

  @override
  String studiesLastStudied(String date) {
    return 'Último estudio: $date';
  }

  @override
  String studiesStartsOn(String date) {
    return 'Inicia el $date';
  }

  @override
  String studiesPendingDeliverables(int count) {
    return '$count pendientes';
  }

  @override
  String studiesExamChip(String date) {
    return 'Examen: $date';
  }

  @override
  String get studiesAllCaughtUpChip => 'Todo al día';

  @override
  String get studiesModalityAnnual => 'Anual';

  @override
  String get studiesModalitySemester => 'Semestral';

  @override
  String get studiesStatusPassed => 'Aprobada';

  @override
  String get studiesStatusPaused => 'Inactiva';

  @override
  String get subjectStatusActiveShort => 'Activa';

  @override
  String get subjectStatusFamilyUpcoming => 'Próxima';

  @override
  String get subjectStatusSheetTitle => 'Estado de la asignatura';

  @override
  String get subjectStatusSheetAutoNote =>
      'Los estados Próxima y Finalizada se asignan automáticamente según las fechas de inicio y fin.';

  @override
  String get subjectStatusDescActive =>
      'Disponible en sesiones Pomodoro, entregas del calendario y recordatorios.';

  @override
  String get subjectStatusDescUpcoming =>
      'Programada para un próximo periodo. Se activará automáticamente en su fecha de inicio.';

  @override
  String get subjectStatusDescEnded =>
      'Su fecha de fin ya pasó. Decide si continúa, fue aprobada o queda inactiva.';

  @override
  String get subjectStatusDescInactive =>
      'Oculta de Pomodoro, listas activas y avisos, conservando todo su historial.';

  @override
  String get subjectStatusDescPassed =>
      'Asignatura superada conservada en modo consulta para estadísticas e historial.';

  @override
  String get subjectStatusActionSetActive => 'Marcar como activa';

  @override
  String get subjectStatusActionEditDates => 'Editar fechas del periodo';

  @override
  String get subjectStatusActionResolve => 'Resolver fin de periodo';

  @override
  String studiesCaptionUpcoming(String date, int days) {
    return 'Empieza el $date · en $days d';
  }

  @override
  String get studiesCaptionInactive =>
      'Oculta de las listas activas · reactívala cuando quieras';

  @override
  String get studiesCaptionPassed =>
      'Completada · se conserva como historial de consulta';

  @override
  String get studiesStatusUpcoming => 'Próximo semestre';

  @override
  String get studiesStatusNextYear => 'Próximo año';

  @override
  String studiesStatusInYears(int years) {
    return 'En $years años';
  }

  @override
  String get studiesStatusEnded => 'Finalizada';

  @override
  String studiesPomosShort(int count) {
    return '$count pomos';
  }

  @override
  String studiesPomosFull(int count) {
    return '$count pomodoros';
  }

  @override
  String get studiesEventsNeedSubjectDesc =>
      'Primero necesitas crear o activar una asignatura para añadir exámenes, proyectos o deberes.';

  @override
  String get studiesNoFilteredEventsTitle => 'Sin actividades en este filtro';

  @override
  String get studiesNoPendingEventsTitle => 'Sin actividades pendientes';

  @override
  String get studiesNoFilteredEventsDesc =>
      'Limpia los filtros activos para ver todas tus entregas y exámenes.';

  @override
  String get studiesNoPendingEventsDesc =>
      'Añade un examen, proyecto o entrega para planificar tu preparación.';

  @override
  String get studiesClearFilters => 'Limpiar filtros';

  @override
  String get subjectDetailDeleteTitle => '¿Eliminar asignatura?';

  @override
  String subjectDetailDeleteBody(String name) {
    return 'Se eliminará \"$name\" junto con sus actividades asociadas. Las sesiones de estudio completadas se conservarán en tu historial general.';
  }

  @override
  String get subjectDetailFallbackTitle => 'Asignatura';

  @override
  String get subjectDetailNotAvailable => 'Asignatura no disponible';

  @override
  String get subjectDetailNoLongerExists => 'Esta asignatura ya no existe.';

  @override
  String get subjectDetailBackToStudies => 'Volver a Estudios';

  @override
  String get subjectDetailEditTooltip => 'Editar asignatura';

  @override
  String get subjectDetailMoreOptions => 'Más opciones';

  @override
  String subjectDetailMarkedPassed(String name) {
    return 'Has marcado $name como aprobada';
  }

  @override
  String get subjectDetailArchived => 'Asignatura desactivada';

  @override
  String get subjectDetailUnmarkPassed => 'Desmarcar aprobada';

  @override
  String get subjectDetailMarkPassed => 'Marcar como aprobada';

  @override
  String get subjectDetailUnarchive => 'Reactivar';

  @override
  String get subjectDetailArchive => 'Desactivar';

  @override
  String get subjectDetailDeleteSubject => 'Eliminar asignatura';

  @override
  String subjectDetailEndsOn(String date) {
    return 'Finaliza: $date';
  }

  @override
  String subjectDetailStartsOn(String date) {
    return 'Inicia: $date';
  }

  @override
  String subjectDetailLastLabel(String date) {
    return 'Último: $date';
  }

  @override
  String get subjectDetailNoSessionsYet => 'Sin sesiones aún';

  @override
  String get subjectDetailStatusUpcoming => 'Próximo periodo';

  @override
  String get subjectDetailStatusExpired => 'Periodo finalizado';

  @override
  String get subjectDetailStatusActive => 'En curso activo';

  @override
  String get subjectDetailCardDedicated => 'DEDICADO';

  @override
  String subjectDetailWeekGoalSub(String done, String target) {
    return '$done / $target sem.';
  }

  @override
  String subjectDetailTotalSessionsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sesiones totales',
      one: 'sesión total',
    );
    return '$count $_temp0';
  }

  @override
  String get subjectDetailCardPomodoros => 'POMODOROS';

  @override
  String get subjectDetailCardPending => 'PENDIENTES';

  @override
  String subjectDetailActivityCountSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'actividades',
      one: 'actividad',
    );
    return '$_temp0';
  }

  @override
  String get subjectDetailCardCompleted => 'COMPLETADAS';

  @override
  String get subjectDetailNoActivitiesSub => 'sin actividades';

  @override
  String subjectDetailOfDeliverablesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'entregas',
      one: 'entrega',
    );
    return 'de $count $_temp0';
  }

  @override
  String subjectDetailStudyCta(String name, int minutes) {
    return 'Estudiar $name ($minutes min)';
  }

  @override
  String get subjectDetailNextExamBadge => 'PRÓXIMO EXAMEN';

  @override
  String subjectDetailAcademicWeight(int weight) {
    return 'Valor $weight%';
  }

  @override
  String get subjectDetailAccumulatedPrep => 'Preparación acumulada';

  @override
  String get subjectDetailTabHistory => 'Historial';

  @override
  String get subjectDetailReadOnlyPassedTitle =>
      'Asignatura aprobada · Modo consulta';

  @override
  String get subjectDetailReadOnlyPassedSub =>
      'Puedes revisar tus estadísticas, entregas completadas e historial de sesiones.';

  @override
  String get subjectDetailReadOnlyPausedTitle =>
      'Asignatura inactiva · Modo consulta';

  @override
  String get subjectDetailReadOnlyPausedSub =>
      'Oculta de nuevas actividades, avisos y sesiones Pomodoro mientras esté inactiva.';

  @override
  String get subjectDetailReadOnlyUpcomingTitle =>
      'Pendiente de inicio · Modo consulta';

  @override
  String get subjectDetailReadOnlyUpcomingSub =>
      'Se activará automáticamente cuando comience su periodo lectivo.';

  @override
  String get subjectDetailReadOnlyExpiredTitle =>
      'Periodo finalizado · Modo consulta';

  @override
  String get subjectDetailReadOnlyExpiredSub =>
      'Consulta el resumen acumulado o resuelve el estado del curso.';

  @override
  String get subjectDetailReactivateActive => 'Reactivar en curso activo';

  @override
  String get subjectDetailNoRecordedActivities => 'Sin actividades registradas';

  @override
  String subjectDetailCreateActivityHint(String name) {
    return 'Crea un examen, proyecto o entrega para seguir tu preparación en $name.';
  }

  @override
  String get subjectDetailNoActivitiesInSubject =>
      'No se registraron actividades en esta asignatura.';

  @override
  String subjectDetailCompletedActivitiesCount(int count) {
    return 'Actividades completadas ($count)';
  }

  @override
  String subjectDetailUncompletedCount(int count) {
    return 'Sin completar ($count)';
  }

  @override
  String get subjectDetailAddActivityBtn => 'Añadir actividad';

  @override
  String subjectDetailCompletedGroupCount(int count) {
    return 'Completadas ($count)';
  }

  @override
  String get subjectDetailNoHistoryTitle => 'Sin sesiones todavía';

  @override
  String get subjectDetailNoHistoryDesc =>
      'Los bloques de estudio completados en esta asignatura aparecerán aquí.';

  @override
  String get subjectDetailGeneralStudy => 'Estudio general';

  @override
  String get createSubjectEditTitle => 'Editar asignatura';

  @override
  String get createSubjectNewTitle => 'Nueva asignatura';

  @override
  String get createSubjectPreviewTitle => 'Vista previa de asignatura';

  @override
  String createSubjectPreviewWithGoal(
    String duration,
    int pomos,
    String modality,
  ) {
    return '$duration/sem (~$pomos pomos) · $modality';
  }

  @override
  String get createSubjectAnnualModality => 'Modalidad anual';

  @override
  String get createSubjectSemesterModality => 'Modalidad semestral';

  @override
  String get createSubjectIdentitySection => 'Identidad académica';

  @override
  String get createSubjectNameLabel => 'Nombre de la asignatura';

  @override
  String get createSubjectNameHint => 'Ej. Física Cuántica';

  @override
  String get createSubjectCodeLabel => 'Código o abreviatura (opcional)';

  @override
  String get createSubjectCodeHint => 'Ej. FIS-201';

  @override
  String get createSubjectIconLabel => 'Icono representativo';

  @override
  String get createSubjectColorLabel => 'Color de identificación';

  @override
  String get createSubjectColorSemantic => 'Color de asignatura';

  @override
  String get createSubjectPlanningGoalsSection => 'Planificación y metas';

  @override
  String get createSubjectTermSection => 'Periodo lectivo';

  @override
  String get createSubjectWeeklyGoal => 'Meta semanal';

  @override
  String createSubjectEstPomos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pomodoros estimados',
      one: 'pomodoro estimado',
    );
    return '~$count $_temp0';
  }

  @override
  String get createSubjectTermDuration => 'Duración del periodo';

  @override
  String get createSubjectStartDate => 'Fecha de inicio';

  @override
  String get createSubjectEndDate => 'Fecha de finalización';

  @override
  String get createSubjectWeeklyResetInfo =>
      'Tu progreso semanal se reinicia cada semana para ayudarte a mantener un ritmo constante.';

  @override
  String get createSubjectNameRequired => 'Escribe el nombre de la asignatura';

  @override
  String get createSubjectDateOrderError =>
      'La fecha de inicio debe ser anterior o igual a la de fin';

  @override
  String get createSubjectSaveBtn => 'Guardar asignatura';

  @override
  String get iconMath => 'Matemáticas';

  @override
  String get iconReading => 'Lectura';

  @override
  String get iconCode => 'Programación';

  @override
  String get iconChemistry => 'Química';

  @override
  String get iconWriting => 'Redacción';

  @override
  String get iconPsychology => 'Psicología';

  @override
  String get iconAcademic => 'Académico';

  @override
  String get iconCalculus => 'Cálculo';

  @override
  String get iconDesign => 'Diseño';

  @override
  String get iconMusic => 'Música';

  @override
  String get iconLanguages => 'Idiomas';

  @override
  String get iconLaw => 'Derecho';

  @override
  String get iconHealth => 'Salud';

  @override
  String get iconGeography => 'Geografía';

  @override
  String get iconEconomics => 'Economía';

  @override
  String get iconBiology => 'Biología';

  @override
  String get iconComputing => 'Informática';

  @override
  String get iconPhysics => 'Física';

  @override
  String get iconEngineering => 'Ingeniería';

  @override
  String get iconSports => 'Deporte';

  @override
  String get iconHistory => 'Historia';

  @override
  String get iconAudiovisual => 'Audiovisual';

  @override
  String get iconSystems => 'Sistemas';

  @override
  String get iconAstronomy => 'Astronomía';

  @override
  String get iconNetworks => 'Redes';

  @override
  String get iconElectronics => 'Electrónica';

  @override
  String get iconPhilosophy => 'Filosofía';

  @override
  String get iconEcology => 'Ecología';

  @override
  String get iconPerformingArts => 'Artes Escénicas';

  @override
  String closureAppliedSnackbar(int passed, int continues, int archived) {
    return 'Cierre aplicado: $passed aprobadas, $continues continúan, $archived archivadas.';
  }

  @override
  String get closureExpiredTitle => 'Fin de periodo académico';

  @override
  String get closureManualTitle => 'Cierre de fin de curso';

  @override
  String closureExpiredBannerTitle(int count) {
    return '$count asignaturas han finalizado su fecha límite';
  }

  @override
  String closureManualBannerTitle(int count) {
    return 'Clasificación de asignaturas ($count activas)';
  }

  @override
  String get closureExpiredBannerSub =>
      'Elige si cada asignatura finalizada continúa, está aprobada o queda inactiva.';

  @override
  String get closureManualBannerSub =>
      'Elige si cada asignatura activa continúa, está aprobada o queda inactiva.';

  @override
  String closureEndedLabel(String date) {
    return 'Finalizó: $date';
  }

  @override
  String get closureDecisionPassed => 'Aprobada';

  @override
  String get closureResultLabel => 'Resultado:';

  @override
  String get closureDecisionContinues => 'Sigue';

  @override
  String get closureDecisionNoContinues => 'No sigue';

  @override
  String get closurePassedInfo =>
      'Estadísticas e historial disponibles en Estudios.';

  @override
  String get closureArchiveInfo =>
      'Puedes restaurarla en cualquier momento desde Estudios.';

  @override
  String closureNextTermRange(String start, String end) {
    return 'Próximo curso: $start – $end';
  }

  @override
  String closureInactiveUntil(String date) {
    return 'Inactiva hasta el $date';
  }

  @override
  String closureConfirmBtn(int count) {
    return 'Confirmar Clasificación ($count)';
  }

  @override
  String get closureEmptyExpiredDesc =>
      'No hay asignaturas cuya fecha límite haya expirado.';

  @override
  String get closureEmptyManualDesc =>
      'No tienes asignaturas activas pendientes de cierre.';

  @override
  String get closureTabSubjects => 'Asignaturas';

  @override
  String get closureTabStats => 'Estadísticas';

  @override
  String get closureStatsTitle => 'Resumen del semestre';

  @override
  String closureStatsPassedChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aprobadas',
      one: '1 aprobada',
    );
    return '$_temp0';
  }

  @override
  String closureStatsContinuesChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count siguen',
      one: '1 sigue',
    );
    return '$_temp0';
  }

  @override
  String closureStatsInactiveChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inactivas',
      one: '1 inactiva',
    );
    return '$_temp0';
  }

  @override
  String get closureStatsTotalTime => 'Tiempo de estudio';

  @override
  String get closureStatsSessions => 'Sesiones';

  @override
  String get closureStatsActiveDays => 'Días activos';

  @override
  String closureStatsAvgPerDay(String duration) {
    return '$duration / día';
  }

  @override
  String get closureStatsActivities => 'Actividades completadas';

  @override
  String get closureStatsBySubject => 'Por asignatura';

  @override
  String get closureStatsByActivityType => 'Por tipo de actividad';

  @override
  String closureStatsMoreSubjects(int count) {
    return '+$count asignaturas más';
  }

  @override
  String get closureShareStatsBtn => 'Compartir imagen';

  @override
  String closureShareStatsText(String duration) {
    return 'Mi resumen del semestre en Have to Study ($duration de estudio)';
  }

  @override
  String get closureShareStatsError =>
      'No se pudo generar la imagen de estadísticas.';

  @override
  String get calendarHeaderSubtitle => 'Calendario académico';

  @override
  String get calendarAddOnDayTooltip =>
      'Añadir actividad en el día seleccionado';

  @override
  String get calendarPrevMonth => 'Mes anterior';

  @override
  String get calendarNextMonth => 'Mes siguiente';

  @override
  String calendarTodayChip(int day) {
    return 'Hoy ($day)';
  }

  @override
  String calendarPendingBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pendientes',
      one: 'pendiente',
    );
    return '$count $_temp0';
  }

  @override
  String calendarCompletedBadge(int count) {
    return '$count completadas';
  }

  @override
  String get calendarClearDayTitle => 'Día despejado';

  @override
  String get calendarClearDayDesc =>
      'No hay entregas ni exámenes programados para esta fecha.';

  @override
  String get calendarNeedSubjectDesc =>
      'Crea o activa una asignatura en Estudios para programar entregas y exámenes en el calendario.';

  @override
  String get calendarAddOnThisDay => 'Añadir actividad este día';

  @override
  String get createEventInactiveTitle => 'Asignatura no activa';

  @override
  String get createEventNeedSubjectTitle => 'Necesitas una asignatura activa';

  @override
  String get createEventInactiveDesc =>
      'Solo puedes editar actividades pertenecientes a asignaturas en curso activo.';

  @override
  String get createEventNeedSubjectDesc =>
      'Crea o reactiva al menos una asignatura en Estudios antes de añadir exámenes, entregas o deberes.';

  @override
  String get createEventEditTitle => 'Editar actividad';

  @override
  String get createEventNewTitle => 'Nueva actividad';

  @override
  String get createEventTypeLabel => 'Tipo de actividad';

  @override
  String get createEventSubjectLabel => 'Asignatura vinculada';

  @override
  String get createEventCreateSubjectFirst =>
      'Primero crea una asignatura activa para vincular esta actividad.';

  @override
  String get createEventTitleLabel => 'Título de la actividad';

  @override
  String get createEventTitleHint => 'Ej. Examen parcial de Cálculo';

  @override
  String get createEventNotesLabel => 'Temario o notas clave (opcional)';

  @override
  String get createEventNotesHint =>
      'Temas incluidos, aula o materiales permitidos...';

  @override
  String get createEventDueDateLabel => 'Fecha límite';

  @override
  String get createEventDueTimeLabel => 'Hora límite';

  @override
  String get createEventStudyGoal => 'Meta de estudio';

  @override
  String get createEventNoStudyGoalSub => 'Sin meta de tiempo de estudio';

  @override
  String createEventEstPomos(String count) {
    return '~$count pomodoros estimados';
  }

  @override
  String get createEventWeightLabel => 'Peso en la nota final (opcional)';

  @override
  String get createEventPriorityActiveSub =>
      'Recibirás recordatorio previo a la entrega';

  @override
  String get createEventPriorityInactiveSub =>
      'Activa para recibir aviso anticipado';

  @override
  String get createEventTitleRequired => 'Escribe un título para la actividad';

  @override
  String get createEventSubjectRequired =>
      'Crea una asignatura antes de guardar una actividad.';

  @override
  String get createEventSaveBtn => 'Guardar actividad';

  @override
  String get eventCardDueToday => 'Vencida hoy';

  @override
  String get eventCardNoSessions => 'Sin sesiones';

  @override
  String eventCardPercentPrepared(int percent) {
    return '$percent% preparado';
  }

  @override
  String eventCardPercentShort(int percent) {
    return '$percent% prep.';
  }

  @override
  String eventCardTargetAchieved(String duration) {
    return '$duration logrados';
  }

  @override
  String eventCardReopenLabel(String title) {
    return 'Reabrir actividad $title';
  }

  @override
  String eventCardCompleteLabel(String title) {
    return 'Marcar actividad $title como completada';
  }

  @override
  String get eventCardMarkPendingTooltip => 'Marcar como pendiente';

  @override
  String get eventCardMarkCompletedTooltip => 'Marcar como completada';

  @override
  String get eventCardCollapseDetails => 'Contraer detalles';

  @override
  String get eventCardViewDetails => 'Ver detalles';

  @override
  String eventCardGradeWeight(int weight) {
    return '$weight% de la nota';
  }

  @override
  String get eventCardPrepProgress => 'Progreso de preparación';

  @override
  String eventCardPercentCompleted(int percent) {
    return '$percent% completado';
  }

  @override
  String eventCardCompletedOnDate(String date) {
    return 'Completada el $date';
  }

  @override
  String get eventCardLastDay => 'Último estudio';

  @override
  String get eventCardStudied => 'Dedicado';

  @override
  String get eventCardRemaining => 'Restante';

  @override
  String get eventCardGoalAchieved => 'Meta lograda';

  @override
  String get eventCardToComplete => 'Por completar';

  @override
  String get eventCardProgressTitle => 'Avance';

  @override
  String get eventCardGoalTitle => 'Meta';

  @override
  String eventCardSessionsCount(int count) {
    return '$count sesiones';
  }

  @override
  String get eventCardDeleteTooltip => 'Eliminar actividad';

  @override
  String get eventCardDeleteTitle => '¿Eliminar actividad?';

  @override
  String eventCardDeleteBody(String title) {
    return 'Se eliminará \"$title\". Las sesiones de estudio ya completadas se conservarán en tu historial.';
  }

  @override
  String get eventCardStudyBtn => 'Estudiar';

  @override
  String eventUndoReopened(String title) {
    return 'Actividad \"$title\" reabierta';
  }

  @override
  String eventUndoCompleted(String title) {
    return 'Actividad \"$title\" completada';
  }

  @override
  String get statsHeaderRelative => 'Estadísticas relativas (%)';

  @override
  String get statsHeaderDefault => 'Rendimiento y constancia';

  @override
  String get statsTabWeek => 'Semana';

  @override
  String get statsTabMonth => 'Mes';

  @override
  String get statsTabGlobal => 'Global';

  @override
  String get statsThisWeek => 'Esta semana';

  @override
  String get statsLastWeek => 'Semana pasada';

  @override
  String statsWeekOf(String range) {
    return 'Semana del $range';
  }

  @override
  String statsWeekShort(String range, int year) {
    return 'Sem. $range $year';
  }

  @override
  String get statsCurrentMonth => 'Mes actual';

  @override
  String get statsPrevWeekAction => 'Semana anterior';

  @override
  String get statsNextWeekAction => 'Semana siguiente';

  @override
  String get statsBackToThisWeek => 'Volver a esta semana';

  @override
  String get statsBackToThisMonth => 'Volver a este mes';

  @override
  String statsUpToDayPrev(String day) {
    return 'hasta $day ant.';
  }

  @override
  String get statsPrevWeekAbbr => 'sem. ant.';

  @override
  String statsUpToMonthDay(int day, String month) {
    return 'hasta $day $month';
  }

  @override
  String statsPrevMonthAbbr(String month) {
    return '$month ant.';
  }

  @override
  String get statsNoTimeRecorded => 'Sin tiempo registrado';

  @override
  String get statsNoTimeThisMonth => 'Sin tiempo este mes';

  @override
  String statsEqualPeriod(String suffix) {
    return 'Igual ($suffix)';
  }

  @override
  String statsAccumulatedSessions(int count) {
    return '$count sesiones acumuladas';
  }

  @override
  String statsWeeklyGoalCycles(int count) {
    return 'Meta semanal: $count ciclos';
  }

  @override
  String statsMonthlyGoalCycles(int count) {
    return 'Meta mensual: $count ciclos';
  }

  @override
  String statsAvgMinsPerCycle(int minutes) {
    return 'Promedio: $minutes min / ciclo';
  }

  @override
  String get statsNoCompletedCycles => 'Sin ciclos completados';

  @override
  String statsDaysInGoal(int done, int target) {
    return '$done de $target días en meta';
  }

  @override
  String get statsNoSessionsInPeriod => 'Sin sesiones en este periodo';

  @override
  String statsDailyGoalMetSubtitle(int hours) {
    return 'Meta diaria de ${hours}h superada';
  }

  @override
  String get statsCardTotalTime => 'TIEMPO TOTAL';

  @override
  String get statsCardCompletedCycles => 'CICLOS COMPLETOS';

  @override
  String get statsCardDailyAverage => 'PROMEDIO DIARIO';

  @override
  String statsDailyGoalSubtitle(int hours) {
    return 'Meta diaria: ${hours}h';
  }

  @override
  String get statsCardDaysOnGoal => 'DÍAS EN META';

  @override
  String get statsCardEfficiency => 'EFICIENCIA';

  @override
  String get statsCardCompliance => 'CUMPLIMIENTO';

  @override
  String get statsCardVariation => 'VARIACIÓN';

  @override
  String statsDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$count $_temp0';
  }

  @override
  String get statsZoneMorning => 'Mañana';

  @override
  String get statsZoneAfternoon => 'Tarde';

  @override
  String get statsZoneEvening => 'Noche';

  @override
  String get statsProductiveSlotTitle => 'Franja más productiva';

  @override
  String statsProductiveSlotPct(int percent, String slot) {
    return 'Concentraste el $percent% de tu estudio en horario de $slot.';
  }

  @override
  String statsProductiveSlotHours(String hours, int percent) {
    return '$hours · Concentraste el $percent% de tu tiempo de estudio en este horario.';
  }

  @override
  String statsDailyGoalLineCaption(int hours) {
    return 'LÍNEA DE META DIARIA: ${hours}H';
  }

  @override
  String get statsThisWeekPaceTitle => 'Ritmo de esta semana';

  @override
  String get statsThatWeekPaceTitle => 'Ritmo de esa semana';

  @override
  String statsWeeklyGoalCaption(int hours) {
    return 'Meta diaria fijada en ${hours}h';
  }

  @override
  String statsGoalFraction(int done, int target) {
    return 'Meta $done/$target';
  }

  @override
  String get statsPctDailyTitle => 'Análisis diario';

  @override
  String get statsPctDailySub =>
      'Cómo se reparte el 100% de tu semana entre cada día';

  @override
  String get statsPctWeekChip => '100% sem.';

  @override
  String statsWeeklyTargetCaption(int days, int hours) {
    return 'META SEMANAL (${days}D): ${hours}H';
  }

  @override
  String get statsThisMonthPaceTitle => 'Ritmo de este mes';

  @override
  String statsMonthPaceTitle(String month) {
    return 'Ritmo de $month';
  }

  @override
  String statsMonthWeeklySub(String month, int year) {
    return 'Evolución semanal en $month $year';
  }

  @override
  String statsMonthGoalChip(int done) {
    return 'Meta $done/4 sem.';
  }

  @override
  String get statsPctMonthTitle => 'Análisis por semanas';

  @override
  String get statsPctThisMonthSub =>
      'Cómo se reparte el 100% de este mes por semana';

  @override
  String statsPctMonthSub(String month) {
    return 'Cómo se reparte el 100% de $month por semana';
  }

  @override
  String get statsPctMonthChip => '100% mes';

  @override
  String get statsGlobalChartTitle => 'Evolución mensual (últ. 10 meses)';

  @override
  String get statsGlobalChartSub =>
      'Tiempo dedicado en cada uno de los últimos 10 meses';

  @override
  String statsGlobalActiveChip(int count) {
    return '$count/10 activos';
  }

  @override
  String get statsPctGlobalTitle => 'Análisis mensual (últ. 10 meses)';

  @override
  String get statsPctGlobalSub =>
      'Cómo se reparte el 100% entre los últimos 10 meses';

  @override
  String get statsPctGlobalChip => '100% (10m)';

  @override
  String get statsDistributionTitle => 'Distribución por asignatura';

  @override
  String get statsDistributionPctSub =>
      'Proporción del 100% dividida por asignatura';

  @override
  String get statsDistributionHoursSub =>
      'Tiempo acumulado por materia en el periodo';

  @override
  String get statsActivityTypeDistributionTitle =>
      'Distribución por tipo de actividad';

  @override
  String get statsActivityTypeDistributionPctSub =>
      'Proporción del 100% dividida por tipo de actividad';

  @override
  String get statsActivityTypeDistributionHoursSub =>
      'Tiempo acumulado por tipo de actividad en el periodo';

  @override
  String get statsNoLinkedActivity => 'Estudio general (sin actividad)';

  @override
  String get statsDeletedActivity => 'Actividad eliminada';

  @override
  String get statsEmptyPeriodTitle => 'Sin actividad en este periodo';

  @override
  String get statsEmptyPastDesc =>
      'No hubo sesiones de estudio registradas en este periodo.';

  @override
  String get statsEmptyCurrentDesc =>
      'Completa sesiones de estudio para visualizar el reparto por asignatura.';

  @override
  String get statsEmptyNoSubjectsDesc =>
      'Crea o activa una asignatura para empezar a registrar tus sesiones de estudio.';

  @override
  String get statsStartStudySession => 'Iniciar sesión de estudio';

  @override
  String get statsFreeUnassigned => 'Sesiones libres (sin asignatura)';

  @override
  String get statsDeletedSubject => 'Asignatura eliminada';

  @override
  String get statsRelCompTitle => 'Comparativa relativa';

  @override
  String get statsRelNoHistory =>
      'Aún no hay historial relativo para comparar.';

  @override
  String get statsRelNoGlobal => 'Sin actividad global';

  @override
  String get statsRelFirstWeekBadge => '1ª sem.';

  @override
  String get statsRelFirstWeekHeadline =>
      'Es tu primera semana registrada; sigue construyendo tu media semanal.';

  @override
  String get statsRelBuildingAvg => 'Construyendo media';

  @override
  String statsRelAheadAvgHeadline(String day) {
    return 'Esta semana (hasta $day) superas tu media semanal anterior.';
  }

  @override
  String statsRelAheadAvgSub(String day) {
    return 'Superando media ($day)';
  }

  @override
  String statsRelNoPriorUpToDay(String day) {
    return 'Sin actividad en semanas anteriores hasta $day.';
  }

  @override
  String get statsRelNoPriorRef => 'Sin referencia previa';

  @override
  String statsRelSteadyAvgHeadline(String day) {
    return 'Esta semana (hasta $day) llevas casi lo mismo que tu media semanal.';
  }

  @override
  String statsRelSteadyAvgSub(String day) {
    return 'Ritmo estable (hasta $day)';
  }

  @override
  String statsRelMoreAvgHeadline(String day, int percent) {
    return 'Esta semana (hasta $day) llevas un $percent% más que tu media semanal.';
  }

  @override
  String statsRelMoreAvgSub(int percent, String day) {
    return '+$percent% vs media (hasta $day)';
  }

  @override
  String statsRelLessAvgHeadline(String day, int percent) {
    return 'Esta semana (hasta $day) llevas un $percent% menos que tu media semanal.';
  }

  @override
  String statsRelLessAvgSub(int percent, String day) {
    return '$percent% vs media (hasta $day)';
  }

  @override
  String get statsRelPrevWeekLabel => 'la semana anterior';

  @override
  String get statsRelPrevMonthLabel => 'el mes anterior';

  @override
  String statsRelNoDataHeadline(String period) {
    return 'Sin actividad registrada todavía para comparar con $period.';
  }

  @override
  String get statsRelNoPriorData => 'Sin datos previos';

  @override
  String statsRelNewPaceHeadline(String period) {
    return 'Has estudiado más que $period, marcando un nuevo ritmo.';
  }

  @override
  String statsRelSurpassingSub(String label) {
    return 'Superando $label';
  }

  @override
  String statsRelNoSessionsVsPeriod(String period) {
    return 'Aún no has registrado sesiones frente a $period.';
  }

  @override
  String get statsRelPendingStart => 'Pendiente de iniciar';

  @override
  String statsRelSimilarHeadline(String period) {
    return 'Has estudiado casi lo mismo que $period.';
  }

  @override
  String statsRelSimilarSub(String label) {
    return 'Similar ($label)';
  }

  @override
  String statsRelMorePeriodHeadline(int percent, String period) {
    return 'Has estudiado un $percent% más que $period.';
  }

  @override
  String statsRelLessPeriodHeadline(int percent, String period) {
    return 'Has estudiado un $percent% menos que $period.';
  }

  @override
  String statsChartBarLabel(String label, String hours) {
    return '$label · ${hours}h';
  }

  @override
  String statsChartWeekTooltip(int week, String start, String end) {
    return 'Sem $week ($start–$end)';
  }

  @override
  String statsChartWeekShort(int week) {
    return 'Sem $week';
  }

  @override
  String get profileDefaultName => 'Estudiante';

  @override
  String get profileTitle => 'Perfil de estudiante';

  @override
  String get profileEditTooltip => 'Editar información';

  @override
  String get profileSectionPerformance => 'Desempeño Académico';

  @override
  String get profileAllTimeBadge => 'HISTÓRICO';

  @override
  String profileSinceDate(String date) {
    return 'Desde $date';
  }

  @override
  String get profileNoRecordsYet => 'Sin registros aún';

  @override
  String get profileFocusCyclesTitle => 'CICLOS FOCUS';

  @override
  String get profileCompletedSessionsSub => 'Sesiones realizadas';

  @override
  String get profileEvaluationsTitle => 'EVALUACIONES';

  @override
  String profileCompletedPctSub(int percent) {
    return '$percent% Completado';
  }

  @override
  String get profileStreakTitle => 'CONSTANCIA';

  @override
  String profileRecordSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return 'Récord: $count $_temp0';
  }

  @override
  String get profileNoActiveStreak => 'Sin racha activa';

  @override
  String get profileActiveSubjectsSection => 'Asignaturas Activas';

  @override
  String get profileDistributionSub => 'Distribución del tiempo por materia';

  @override
  String get profileManageBtn => 'Gestionar';

  @override
  String get profileNoActiveSubjectsTitle => 'Sin asignaturas activas';

  @override
  String get profileNoActiveSubjectsDesc =>
      'Añade o activa asignaturas para visualizar su progreso aquí.';

  @override
  String get profileViewSubjectsBtn => 'Ver asignaturas';

  @override
  String profileAccumulatedHours(int hours) {
    return '${hours}h acumuladas';
  }

  @override
  String profileCyclesCount(int count) {
    return '$count ciclos';
  }

  @override
  String get profileUpdatedSnackbar => 'Perfil actualizado correctamente';

  @override
  String get profileAvatarPickerTitle => 'Elige tu avatar de estudiante';

  @override
  String get profileUseInitialsTitle => 'Usar mis iniciales';

  @override
  String profileUseInitialsSub(String initials) {
    return 'Mostrar iniciales \"$initials\" con fondo terracota';
  }

  @override
  String get profileAcademicAvatarsHeader => 'AVATARES ACADÉMICOS';

  @override
  String get profileCustomImageHeader => 'IMAGEN PERSONALIZADA (LOCAL)';

  @override
  String get profilePickDeviceImage => 'Seleccionar imagen del dispositivo';

  @override
  String get profileEditDialogTitle => 'Editar Perfil de Estudiante';

  @override
  String get profileChangePhoto => 'Cambiar foto de perfil';

  @override
  String get profileFullNameField => 'Nombre Completo';

  @override
  String get profileDegreeField => 'Carrera o Titulación';

  @override
  String avatarSemanticOpen(String name) {
    return 'Abrir perfil de estudiante ($name)';
  }

  @override
  String avatarSemanticDefault(String name) {
    return 'Avatar de $name';
  }

  @override
  String avatarSemanticChange(String name) {
    return 'Cambiar avatar de $name';
  }

  @override
  String avatarSemanticProfile(String name) {
    return 'Perfil de $name';
  }

  @override
  String get avatarGrad => 'Profesor';

  @override
  String get avatarCode => 'Desarrollador';

  @override
  String get avatarZen => 'Médico';

  @override
  String get avatarBooks => 'Lector';

  @override
  String get avatarRocket => 'Ingeniero';

  @override
  String get avatarScience => 'Científico';

  @override
  String get avatarCoffee => 'Chef';

  @override
  String get avatarMusic => 'Músico';

  @override
  String get avatarArt => 'Diseñador';

  @override
  String get avatarFire => 'Arquitecto';

  @override
  String get avatarLaptop => 'Abogado';

  @override
  String get avatarStar => 'Psicólogo';

  @override
  String get settingsGoalsSection => 'Metas y Estadísticas';

  @override
  String get settingsDailyGoalTitle => 'Meta diaria de estudio';

  @override
  String get settingsDailyGoalSub =>
      'Objetivo diario para medir tu avance de hoy';

  @override
  String get settingsWeeklyDaysTitle => 'Días de estudio por semana';

  @override
  String get settingsWeeklyDaysSub =>
      'Multiplica tu meta diaria para calcular las metas globales de Estadísticas';

  @override
  String get settingsWeeklyRefPrefix => 'Referencia semanal en Estadísticas: ';

  @override
  String settingsWeeklyRefValue(int hours) {
    return '$hours h/sem.';
  }

  @override
  String settingsWeeklyRefFormula(int dailyHours, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return ' ($dailyHours h × $days $_temp0)';
  }

  @override
  String get settingsSubjectWeeklyGoalTitle => 'Meta semanal por asignatura';

  @override
  String get settingsSubjectWeeklyGoalSub =>
      'Muestra y permite configurar un objetivo semanal en cada materia';

  @override
  String get settingsPercentageStatsTitle => 'Estadísticas en porcentajes';

  @override
  String get settingsPercentageStatsSub =>
      'Usa comparativas relativas y porcentajes en Inicio y Estadísticas sin mostrar tiempos acumulados';

  @override
  String get settingsTimerSection => 'Temporizador de Enfoque';

  @override
  String get settingsFocusSub => 'Bloque de alta concentración';

  @override
  String get settingsShortBreakSub => 'Pausa para hidratación o estiramiento';

  @override
  String get settingsLongBreakSub =>
      'Recuperación profunda de fatiga cognitiva';

  @override
  String get settingsCyclesSub => 'Sesiones antes del descanso largo';

  @override
  String get settingsAutoBreaksSub =>
      'Transición inmediata sin tocar la pantalla';

  @override
  String get settingsAutoFocusTitle =>
      'Iniciar siguiente pomodoro automáticamente';

  @override
  String get settingsAutoFocusSub => 'Mantén una inercia continua de estudio';

  @override
  String get settingsKeepAwakeTitle => 'Prevenir bloqueo de pantalla';

  @override
  String get settingsKeepAwakeSub =>
      'Mantiene el dial visible durante el ciclo';

  @override
  String get settingsSoundsSection => 'Sonidos y Notificaciones';

  @override
  String get settingsCompletionAlarm => 'Alarma de fin de Pomodoro';

  @override
  String get settingsBreakCompletionAlarm => 'Alarma de fin de descanso';

  @override
  String get settingsTestSound => 'Probar sonido';

  @override
  String get settingsStopSound => 'Detener';

  @override
  String get settingsSoundZen => 'Campana zen';

  @override
  String get settingsSoundBowl => 'Campanilla';

  @override
  String get settingsSoundSoft => 'Tono suave';

  @override
  String get settingsSoundCustomBtn => 'Elegir archivo de audio';

  @override
  String settingsSoundCustomSelected(String name) {
    return 'Personalizado: $name';
  }

  @override
  String get settingsSoundTooLong =>
      'El archivo de audio debe durar 30 segundos o menos.';

  @override
  String get settingsSoundInvalid =>
      'No se pudo cargar el archivo de audio seleccionado.';

  @override
  String get settingsAudioTrimTitle => 'Seleccionar segmento de alarma';

  @override
  String settingsAudioTrimSubtitle(String name, String duration) {
    return 'Elige hasta 30 segundos de «$name» ($duration).';
  }

  @override
  String get settingsAudioTrimStart => 'Inicio';

  @override
  String get settingsAudioTrimEnd => 'Fin';

  @override
  String settingsAudioTrimDuration(int seconds) {
    return 'Segmento: ${seconds}s (máx. 30s)';
  }

  @override
  String get settingsAudioTrimLoop => 'Repetir segmento';

  @override
  String get settingsAudioTrimPlay => 'Reproducir';

  @override
  String get settingsAudioTrimPause => 'Pausar';

  @override
  String get settingsAudioTrimSave => 'Usar este segmento';

  @override
  String get settingsLiveNotifTitle => 'Notificación en vivo durante la sesión';

  @override
  String get settingsLiveNotifSub =>
      'Muestra la tarea y el tiempo restante fijos en la barra de notificaciones';

  @override
  String get settingsUnattendedTitle => 'Aviso de asignatura desatendida';

  @override
  String get settingsUnattendedSub =>
      'Alerta si pasan días sin sesiones en una materia activa';

  @override
  String get settingsPriorityNoticeTitle => 'Aviso de actividades prioritarias';

  @override
  String get settingsPriorityNoticeSub =>
      'Días de antelación para notificar actividades prioritarias';

  @override
  String get settingsAcademicSection => 'Gestión Académica y Fin de Curso';

  @override
  String get settingsCourseClosureTitle => 'Cierre de Fin de Curso';

  @override
  String get settingsCourseClosureSub =>
      'Revisa y clasifica tus asignaturas para determinar cuáles continúan el próximo ciclo y cuáles has aprobado o finalizado.';

  @override
  String get settingsBackupSection => 'Copias de Seguridad y Almacenamiento';

  @override
  String get settingsAutoBackupTitle => 'Copia automática periódica';

  @override
  String settingsAutoBackupOnSub(int days) {
    return 'Cada $days días se creará una copia interna';
  }

  @override
  String get settingsAutoBackupOffSub => 'Copia automática desactivada';

  @override
  String get settingsBackupFreqTitle => 'Frecuencia de respaldo';

  @override
  String settingsLastBackupDate(String date) {
    return 'Última: $date';
  }

  @override
  String get settingsFirstBackupPending =>
      'Pendiente de realizar la primera copia';

  @override
  String get settingsCreateLocalBackup => 'Crear copia de seguridad local';

  @override
  String get settingsSnapshotSaved => 'Instantánea guardada en el dispositivo';

  @override
  String settingsSnapshotSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copias guardadas en el dispositivo (máx. 5)',
      one: '1 copia guardada en el dispositivo (máx. 5)',
    );
    return '$_temp0';
  }

  @override
  String get settingsCreateLocalBackupSub =>
      'Crea un punto de respaldo interno en tu teléfono';

  @override
  String settingsLocalBackupCreated(String date) {
    return 'Copia de seguridad local creada ($date).';
  }

  @override
  String get autoBackupToastTitle => 'Copia automática guardada';

  @override
  String get autoBackupToastSubtitle =>
      'Tus datos están protegidos en este dispositivo.';

  @override
  String get settingsRestoreLocalTitle => 'Restaurar Copia Local';

  @override
  String settingsRestoreLocalBody(String date, String file) {
    return 'Se restaurarán los datos desde la copia de seguridad local seleccionada:\n\n• Fecha: $date\n• Archivo: $file\n\n¿Deseas sobreescribir los datos actuales?';
  }

  @override
  String get settingsRestoreAction => 'Restaurar';

  @override
  String get settingsLocalRestoredSnackbar =>
      '¡Copia de seguridad local restaurada exitosamente!';

  @override
  String get settingsRestoreLocalTile => 'Restaurar última copia';

  @override
  String get settingsRestoreLocalSub =>
      'Restaura la instantánea más reciente guardada en la app';

  @override
  String get settingsChooseBackupTile => 'Elegir copia para restaurar';

  @override
  String settingsChooseBackupSub(int count) {
    return 'Selecciona una de tus copias locales guardadas ($count/5)';
  }

  @override
  String get settingsChooseBackupEmptySub =>
      'Aún no hay copias locales guardadas';

  @override
  String get settingsChooseBackupSheetTitle => 'Elegir copia para restaurar';

  @override
  String get settingsChooseBackupSheetSubtitle =>
      'Se conservan las 5 copias locales más recientes';

  @override
  String get settingsLatestBackupBadge => 'Más reciente';

  @override
  String get settingsExportJsonTile => 'Exportar como archivo JSON (.json)';

  @override
  String get settingsExportJsonSub =>
      'Exporta asignaturas, tareas y sesiones en formato JSON transferible';

  @override
  String get settingsImportJsonTile => 'Importar desde archivo JSON (.json)';

  @override
  String get settingsImportJsonSub =>
      'Selecciona un archivo .json desde tu explorador para cargar datos';

  @override
  String get settingsImportDialogTitle => 'Importar Archivo JSON';

  @override
  String settingsFileLabel(String name) {
    return 'Archivo: $name';
  }

  @override
  String get settingsDetectedContent => 'Contenido detectado:';

  @override
  String settingsImportSubjectsCount(int count) {
    return '• $count asignaturas';
  }

  @override
  String settingsImportEventsCount(int count) {
    return '• $count actividades';
  }

  @override
  String settingsImportSessionsCount(int count) {
    return '• $count sesiones de estudio';
  }

  @override
  String get settingsImportConfirmPrompt =>
      '¿Deseas restaurar e importar estos datos en la aplicación?';

  @override
  String get settingsImportBtn => 'Importar';

  @override
  String settingsImportedSnackbar(String file) {
    return '¡Datos importados con éxito desde $file!';
  }

  @override
  String get settingsDeleteAllTile => 'Borrar todos los datos locales';

  @override
  String get settingsDeleteAllSub =>
      'Acción irreversible en el almacenamiento interno';

  @override
  String get settingsDeleteAllDialogTitle => '¿Borrar todos los datos locales?';

  @override
  String get settingsDeleteAllDialogBody =>
      'Esta acción eliminará todas las asignaturas, tareas, sesiones de estudio y configuraciones de este dispositivo, devolviendo la app a su estado inicial de bienvenida.';

  @override
  String get settingsDeleteAllBtn => 'Borrar Todo';

  @override
  String get settingsSystemPrefsSection => 'Preferencias de Sistema';

  @override
  String get settingsThemeTitle => 'Aspecto visual';

  @override
  String get settingsThemeSub => 'Diseñado con calma y alto contraste';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String get settingsLanguageSub => 'Idioma del sistema o selección manual';

  @override
  String get settingsTimeFormatTitle => 'Formato de hora';

  @override
  String get settingsTimeFormatSub => 'Estilo de registro horario';

  @override
  String get settingsTime24h => '24 h';

  @override
  String get settingsTime12h => '12 h';

  @override
  String get settingsWeekStartTitle => 'Inicio de semana';

  @override
  String get settingsWeekStartSub => 'Calendario y métricas semanales';

  @override
  String get settingsMonday => 'Lunes';

  @override
  String get settingsSunday => 'Domingo';

  @override
  String get settingsResetDefaultsBtn => 'Restablecer ajustes predeterminados';

  @override
  String get settingsResetDefaultsTitle =>
      '¿Restablecer ajustes predeterminados?';

  @override
  String get settingsResetDefaultsBody =>
      'Esta acción restaurará los valores predeterminados de Pomodoro (25 min concentración, 5 min descanso corto, 15 min descanso largo, 4 ciclos por ronda), el objetivo diario (3 h), el sonido y las preferencias del sistema.\n\nTus asignaturas, actividades e historial de sesiones permanecerán intactos.';

  @override
  String get settingsResetAction => 'Restablecer';

  @override
  String get settingsResetSnackbar =>
      'Ajustes restablecidos a sus valores predeterminados.';

  @override
  String get settingsDiagnosticsSection => 'Diagnóstico y Soporte';

  @override
  String get settingsNoErrorsTitle => 'Sin errores registrados';

  @override
  String get settingsNoErrorsSub =>
      'Si ocurre algún problema, su código aparecerá aquí para que puedas enviarlo a soporte.';

  @override
  String get settingsTapReportHint =>
      'Toca un registro para ver o copiar su código de soporte';

  @override
  String get settingsClearBtn => 'Limpiar';

  @override
  String get settingsPrivacyTitle => 'Tus datos se quedan aquí';

  @override
  String get settingsPrivacyBadge => '100% local';

  @override
  String get settingsPrivacyBody =>
      'Tus asignaturas, tareas y sesiones se guardan solo en este dispositivo, sin cuentas ni nube. Si cambias de móvil o desinstalas la app, exporta antes una copia de seguridad.';

  @override
  String get settingsDebugSection => 'Herramientas de Desarrollo (Debug)';

  @override
  String get settingsLoadDemoTitle => 'Cargar datos de demostración';

  @override
  String get settingsLoadDemoSub =>
      'Rellena asignaturas, entregas y sesiones de prueba (guarda copia local previa).';

  @override
  String get settingsLoadDemoLanguageBody =>
      'Elige el idioma de los datos de prueba.';

  @override
  String get settingsDemoLoadedSnackbar => 'Datos de demostración cargados.';

  @override
  String get settingsDebugAlertsTitle => 'Probar avisos y notificaciones';

  @override
  String get settingsDebugAlertsDelayedSub =>
      'Programa la alarma real a 5 segundos vista para probar pantalla bloqueada o segundo plano.';

  @override
  String get settingsDebugAlertsInstantSub =>
      'Dispara al instante la notificación del sistema (y sonido en avisos de temporizador).';

  @override
  String get settingsDebugInstant => 'Al instante';

  @override
  String get settingsDebugIn5s => 'En 5 s (2º plano)';

  @override
  String settingsDebugScheduledToast(String label) {
    return '$label programado en 5 s (puedes bloquear la pantalla).';
  }

  @override
  String settingsDebugTriggeredToast(String label) {
    return 'Aviso disparado: $label';
  }

  @override
  String get settingsDebugPomoFocusTitle => 'Fin de Pomodoro (concentración)';

  @override
  String settingsDebugPomoFocusSub(String sound, String subject) {
    return 'Notificación y alarma \"$sound\" en $subject';
  }

  @override
  String get settingsDebugShortBreakTitle => 'Fin de descanso corto';

  @override
  String get settingsDebugShortBreakSub =>
      'Aviso de fin de pausa breve y vuelta al estudio';

  @override
  String get settingsDebugLongBreakTitle => 'Fin de descanso largo';

  @override
  String get settingsDebugLongBreakSub =>
      'Aviso tras completar una ronda entera de ciclos';

  @override
  String get settingsDebugCountdownTitle => 'Cuenta atrás real a 5 s del final';

  @override
  String get settingsDebugShortBreakCountdownTitle =>
      'Descanso corto a 5 s del final';

  @override
  String homeBlocksAverageSub(String duration) {
    return 'Media de $duration por bloque';
  }

  @override
  String homeBlocksGlobalAverageSub(String duration) {
    return 'Media global: $duration';
  }

  @override
  String get settingsDebugLongBreakCountdownTitle =>
      'Descanso largo a 5 s del final';

  @override
  String get settingsDebugBreakCountdownSub =>
      'Abre la sesión activa a 00:05 para probar la transición al terminar el descanso';

  @override
  String get settingsDebugCountdownSub =>
      'Abre la sesión activa en 00:05 para probar transición real sin sumar horas falsas';

  @override
  String get settingsDebugUnattendedTitle =>
      'Asignatura desatendida (con días sin estudio)';

  @override
  String settingsDebugUnattendedSub(int days, String subject) {
    return 'Simula más de $days días sin estudiar $subject';
  }

  @override
  String get settingsDebugNoSessionTitle =>
      'Asignatura desatendida (sin primera sesión)';

  @override
  String settingsDebugNoSessionSub(String subject) {
    return 'Variante cuando $subject aún no registra ningún pomodoro';
  }

  @override
  String get settingsDebugPriorityTitle => 'Actividad prioritaria próxima';

  @override
  String settingsDebugPrioritySub(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return 'Recordatorio con $days $_temp0 de antelación';
  }

  @override
  String get settingsDebugClosureTitle =>
      'Aviso de Fin de Curso (asignatura vencida)';

  @override
  String get settingsDebugClosureSub =>
      'Abre la pantalla de resolución de periodo vencido';

  @override
  String get settingsDebugErrorModalTitle =>
      'Modal de aviso de diagnóstico (HTS-*)';

  @override
  String get settingsDebugErrorModalSub =>
      'Previsualiza el diálogo de soporte sin guardar errores en el historial';

  @override
  String get settingsDebugGoalModalTitle => 'Modal de actividad completada';

  @override
  String get settingsDebugGoalModalSub =>
      'Previsualiza el diálogo de objetivo cumplido sin modificar actividades';

  @override
  String get settingsDebugGoalModalSampleTitle => 'Práctica 3';

  @override
  String get settingsDebugGoalModalSampleSubject => 'Cálculo II';

  @override
  String get settingsDebugTimerJumpTitle => 'Ajustar minuto del temporizador';

  @override
  String get settingsDebugTimerJumpSub =>
      'Mueve Pomodoro (restante) o Sin límites (transcurrido) al minuto deseado';

  @override
  String get settingsDebugTimerJumpMinutesLabel => 'Minutos';

  @override
  String get settingsDebugTimerJumpPomodoroHint =>
      'Establece el tiempo restante de la fase actual de Pomodoro.';

  @override
  String get settingsDebugTimerJumpUnboundedHint =>
      'Establece el tiempo transcurrido del cronómetro Sin límites.';

  @override
  String get settingsDebugTimerJumpApplyBtn => 'Aplicar';

  @override
  String get settingsDebugAutoBackupToastTitle =>
      'Toast superior de copia automática';

  @override
  String get settingsDebugAutoBackupToastSub =>
      'Previsualiza el aviso superior sin crear un archivo de respaldo';

  @override
  String get notifChannelPomoName => 'Temporizador Pomodoro';

  @override
  String get notifChannelPomoDesc =>
      'Notificaciones y alertas al finalizar tus sesiones de concentración y descansos';

  @override
  String get notifChannelOngoingName => 'Sesión en curso';

  @override
  String get notifChannelOngoingDesc =>
      'Notificación permanente con el progreso en tiempo real del temporizador activo';

  @override
  String get notifChannelPriorityName => 'Actividades Prioritarias';

  @override
  String get notifChannelPriorityDesc =>
      'Alertas con antelación para actividades prioritarias';

  @override
  String get notifChannelUnattendedName => 'Asignaturas Desatendidas';

  @override
  String get notifChannelUnattendedDesc =>
      'Alertas para asignaturas activas que llevan días sin sesiones de estudio';

  @override
  String get notifPomoFocusTitle => '¡Pomodoro completado!';

  @override
  String notifPomoFocusBodyNamed(String subject) {
    return 'Completaste tu sesión de $subject. ¡Momento de descansar!';
  }

  @override
  String get notifPomoFocusBodyGeneric =>
      '¡Excelente trabajo! Has completado tu tiempo de estudio. ¡Tómate un descanso!';

  @override
  String get notifPomoShortBreakTitle => '¡Descanso terminado!';

  @override
  String get notifPomoShortBreakBody =>
      'Tu descanso corto ha concluido. ¿Listo para concentrarte de nuevo?';

  @override
  String get notifPomoLongBreakTitle => '¡Descanso largo finalizado!';

  @override
  String get notifPomoLongBreakBody =>
      'Has recargado energías. ¡Hora de iniciar una nueva ronda de concentración!';

  @override
  String notifPriorityBody(String subject, String date, String days) {
    return 'La actividad de $subject vence el $date ($days de antelación). ¡No la dejes para el final!';
  }

  @override
  String notifUnattendedTitle(String subject) {
    return '¡No descuides $subject!';
  }

  @override
  String notifUnattendedNoSessionsBody(String subject) {
    return 'Aún no has registrado sesiones en $subject. ¡Dedícale un pomodoro hoy!';
  }

  @override
  String notifUnattendedDaysBody(String days, String subject) {
    return 'Llevas más de $days sin estudiar $subject. ¡Mantén el ritmo con una sesión!';
  }

  @override
  String notifOngoingStartPrefix(String time) {
    return 'Inicio $time';
  }

  @override
  String notifOngoingPausedPrefix(String time) {
    return 'En pausa · Inicio $time';
  }

  @override
  String get notifOngoingShortBreak => 'Descanso corto';

  @override
  String get notifOngoingLongBreak => 'Descanso largo';

  @override
  String get notifOngoingBtnPause => 'Pausar';

  @override
  String get notifOngoingBtnResume => 'Reanudar';

  @override
  String get notifOngoingBtnBreak => 'Descanso';

  @override
  String get notifOngoingBtnFocus => 'Enfoque';

  @override
  String get notifOngoingBtnSave => 'Guardar';

  @override
  String get notifOngoingBtnReset => 'Reiniciar';

  @override
  String backupShareSubject(String date) {
    return 'Copia de seguridad Have to Study ($date)';
  }

  @override
  String get backupShareText =>
      'Exportación completa de datos de Have to Study en formato JSON.';

  @override
  String get errorModalCloseTooltip => 'Cerrar aviso';

  @override
  String get errorModalSupportCodeLabel =>
      'Código para soporte (envíalo indicando qué estabas haciendo)';

  @override
  String get errorModalCopied => 'Copiado';

  @override
  String get errorModalCopy => 'Copiar';

  @override
  String get errorModalHideDetails => 'Ocultar detalles técnicos';

  @override
  String get errorModalShowDetails => 'Ver detalles técnicos';

  @override
  String get errorModalModule => 'Módulo';

  @override
  String get errorModalException => 'Excepción';

  @override
  String get errorModalOrigin => 'Origen';

  @override
  String get errorModalTime => 'Hora';

  @override
  String get errorModalReportCopied => 'Informe copiado';

  @override
  String get errorModalCopyReport => 'Copiar informe';

  @override
  String get errorModalSendSupport => 'Enviar a soporte';

  @override
  String get errorModalSendCode => 'Enviar error';

  @override
  String get errorSummaryCode => 'Código';

  @override
  String get errorSummaryCategory => 'Categoría';

  @override
  String get errorSummaryModule => 'Módulo';

  @override
  String get errorSummaryException => 'Excepción';

  @override
  String get errorSummaryLocation => 'Ubicación';

  @override
  String get errorSummaryDate => 'Fecha';

  @override
  String errorModalShareSubject(String code) {
    return 'Reporte de error Have to Study · $code';
  }

  @override
  String errorModalShareBody(String summary) {
    return '$summary\n\nQué estaba haciendo cuando ocurrió:\n[Escribe aquí brevemente los pasos]';
  }

  @override
  String get errOriginApp => 'Arranque y Núcleo';

  @override
  String get errOriginPomodoro => 'Temporizador Pomodoro';

  @override
  String get errOriginActiveSession => 'Sesión Activa';

  @override
  String get errOriginSubjects => 'Asignaturas y Curso';

  @override
  String get errOriginEvents => 'Actividades y Entregas';

  @override
  String get errOriginCalendar => 'Calendario';

  @override
  String get errOriginStatistics => 'Estadísticas';

  @override
  String get errOriginProfile => 'Perfil y Avatar';

  @override
  String get errOriginSettings => 'Ajustes y Copias';

  @override
  String get errOriginOnboarding => 'Bienvenida';

  @override
  String get errOriginDatabase => 'Base de Datos Local';

  @override
  String get errDb101Title => 'No se pudo abrir tu base de datos local';

  @override
  String get errDb101Msg =>
      'El almacenamiento interno de la aplicación no respondió al iniciar o actualizar los datos.';

  @override
  String get errDb101Rec =>
      'Cierra la aplicación por completo y vuelve a abrirla. Si persiste, comprueba que tengas espacio libre en el teléfono.';

  @override
  String get errDb102Title => 'No se pudieron guardar los cambios';

  @override
  String get errDb102Msg =>
      'Se detectó una referencia a una asignatura o actividad que ya no existe.';

  @override
  String get errDb102Rec =>
      'Vuelve a la pantalla anterior para actualizar el listado e inténtalo de nuevo.';

  @override
  String get errDb103Title =>
      'No se pudo escribir en la memoria del dispositivo';

  @override
  String get errDb103Msg =>
      'El sistema bloqueó el guardado local o no queda espacio disponible.';

  @override
  String get errDb103Rec =>
      'Libera espacio de almacenamiento en tu dispositivo y repite la acción.';

  @override
  String get errDb104Title => 'No se pudieron cargar tus datos guardados';

  @override
  String get errDb104Msg =>
      'Ocurrió un problema al leer tus asignaturas, entregas o historial de estudio.';

  @override
  String get errDb104Rec =>
      'Reinicia la aplicación. Si cuentas con una copia local, puedes restaurarla desde Ajustes.';

  @override
  String get errDb105Title => 'No se completó el restablecimiento de datos';

  @override
  String get errDb105Msg =>
      'Una operación activa impidió limpiar por completo el almacenamiento interno.';

  @override
  String get errDb105Rec =>
      'Detén cualquier sesión de estudio en curso y vuelve a intentarlo desde Ajustes.';

  @override
  String get errBkp201Title => 'El archivo seleccionado no es un JSON válido';

  @override
  String get errBkp201Msg =>
      'El archivo está incompleto o su formato de texto ha sido alterado.';

  @override
  String get errBkp201Rec =>
      'Selecciona un archivo .json generado desde «Exportar» en Have to Study sin editarlo manualmente.';

  @override
  String get errBkp202Title =>
      'Este archivo no corresponde a una copia de Have to Study';

  @override
  String get errBkp202Msg =>
      'El documento no incluye las secciones de asignaturas o sesiones esperadas, o contiene elementos dañados.';

  @override
  String get errBkp202Rec =>
      'Elige un archivo de copia de seguridad exportado desde la aplicación.';

  @override
  String get errBkp203Title => 'Esta copia requiere actualizar la aplicación';

  @override
  String get errBkp203Msg =>
      'El respaldo se generó con una versión más reciente de Have to Study.';

  @override
  String get errBkp203Rec =>
      'Actualiza la aplicación desde Google Play y vuelve a importar el archivo.';

  @override
  String get errBkp204Title => 'No se encontró ninguna copia local guardada';

  @override
  String get errBkp204Msg =>
      'Aún no se ha generado un respaldo interno en este dispositivo o ya fue eliminado.';

  @override
  String get errBkp204Rec =>
      'Crea primero una copia local en Ajustes o utiliza «Importar desde archivo JSON».';

  @override
  String get errBkp205Title => 'No se pudo guardar la copia de seguridad local';

  @override
  String get errBkp205Msg =>
      'El sistema impidió escribir el archivo de respaldo en el directorio interno.';

  @override
  String get errBkp205Rec =>
      'Comprueba el espacio libre de tu teléfono e inténtalo de nuevo.';

  @override
  String get errBkp206Title => 'No se pudo exportar el archivo JSON';

  @override
  String get errBkp206Msg =>
      'Falló la preparación del documento temporal o la apertura del menú para compartir.';

  @override
  String get errBkp206Rec =>
      'Vuelve a pulsar exportar y selecciona una app o carpeta de destino en tu dispositivo.';

  @override
  String get errBkp207Title =>
      'La restauración se detuvo para proteger tus datos';

  @override
  String get errBkp207Msg =>
      'Ocurrió un problema al importar los registros. Tus datos actuales no se han modificado.';

  @override
  String get errBkp207Rec =>
      'Verifica que el archivo de copia esté íntegro y vuelve a intentarlo.';

  @override
  String get errFil301Title => 'No se pudo abrir el selector de archivos';

  @override
  String get errFil301Msg =>
      'El explorador de archivos o galería de Android no respondió a tiempo.';

  @override
  String get errFil301Rec =>
      'Cierra otras aplicaciones abiertas en segundo plano y vuelve a intentarlo.';

  @override
  String get errFil302Title => 'No se pudo leer el archivo elegido';

  @override
  String get errFil302Msg =>
      'Es posible que el archivo esté en la nube sin descargar o que Android no haya concedido acceso.';

  @override
  String get errFil302Rec =>
      'Guarda una copia del archivo en el almacenamiento interno del teléfono y selecciónala de nuevo.';

  @override
  String get errFil303Title => 'No se pudo actualizar tu imagen de perfil';

  @override
  String get errFil303Msg =>
      'Falló el guardado de la imagen seleccionada en el almacenamiento privado de la app.';

  @override
  String get errFil303Rec =>
      'Prueba con otra imagen en formato JPG o PNG desde tu galería local.';

  @override
  String get errNtf401Title => 'No se pudieron preparar las alertas locales';

  @override
  String get errNtf401Msg =>
      'El servicio de notificaciones del dispositivo no respondió durante la configuración.';

  @override
  String get errNtf401Rec =>
      'Puedes seguir estudiando con normalidad; reinicia la aplicación si necesitas activar los avisos.';

  @override
  String get errNtf402Title => 'Los avisos están desactivados en tu teléfono';

  @override
  String get errNtf402Msg =>
      'Android tiene bloqueadas las notificaciones para Have to Study.';

  @override
  String get errNtf402Rec =>
      'Actívalas en Ajustes del sistema → Aplicaciones → Have to Study → Notificaciones.';

  @override
  String get errNtf403Title => 'No se pudo programar el recordatorio';

  @override
  String get errNtf403Msg =>
      'El sistema operativo rechazó el registro de la alerta en segundo plano.';

  @override
  String get errNtf403Rec =>
      'Tus datos se han guardado igualmente; edita la actividad más tarde si deseas reprogramar el aviso.';

  @override
  String get errTmr501Title =>
      'No se pudo actualizar el estado del temporizador';

  @override
  String get errTmr501Msg =>
      'Ocurrió un fallo al guardar el progreso del bloque de estudio activo.';

  @override
  String get errTmr501Rec =>
      'Pausa y reanuda el temporizador para sincronizarlo de nuevo.';

  @override
  String get errTmr502Title => 'No se pudo registrar la sesión completada';

  @override
  String get errTmr502Msg =>
      'El tiempo de estudio concluyó, pero falló su registro en el historial local.';

  @override
  String get errTmr502Rec =>
      'Pulsa Reintentar para guardar la sesión sin perder tu progreso.';

  @override
  String get errVal601Title => 'Revisa los datos introducidos';

  @override
  String get errVal601Msg =>
      'Alguno de los valores o fechas está fuera del rango permitido.';

  @override
  String get errVal601Rec =>
      'Comprueba las fechas de inicio, fin y objetivos antes de volver a guardar.';

  @override
  String get errVal602Title => 'Esta acción ya no está disponible';

  @override
  String get errVal602Msg =>
      'El estado de la asignatura o actividad cambió antes de completar la operación.';

  @override
  String get errVal602Rec =>
      'Actualiza la pantalla y comprueba que la asignatura siga activa.';

  @override
  String get errUi901Title => 'Ocurrió un problema al mostrar este apartado';

  @override
  String get errUi901Msg =>
      'Un componente visual encontró un estado imprevisto, pero tus datos siguen intactos.';

  @override
  String get errUi901Rec =>
      'Cierra este aviso o vuelve a entrar en la pantalla.';

  @override
  String get errSys902Title => 'Ocurrió un fallo inesperado';

  @override
  String get errSys902Msg =>
      'Una operación interna no pudo completarse correctamente.';

  @override
  String get errSys902Rec =>
      'Tus datos están a salvo; si se repite, copia el código y envíalo a soporte.';

  @override
  String errorFallbackWidgetTitle(String code) {
    return 'Código: $code';
  }

  @override
  String get statsPctEmptyHint =>
      'Completa sesiones en este periodo para ver cómo se reparte el 100%.';

  @override
  String get createSubjectPeriodSectionLabel => 'Periodo académico';

  @override
  String get createSubjectPeriodPrevTooltip => 'Periodo anterior';

  @override
  String get createSubjectPeriodNextTooltip => 'Periodo siguiente';

  @override
  String get createSubjectPeriodCustom => 'Personalizado';

  @override
  String get createSubjectSemCurrent => 'Semestre actual';

  @override
  String get createSubjectSemFirstThisYear => 'Primer semestre de este curso';

  @override
  String get createSubjectSemSecondThisYear => 'Segundo semestre de este curso';

  @override
  String get createSubjectSemFirstNextYear =>
      'Primer semestre del próximo curso';

  @override
  String get createSubjectSemSecondNextYear =>
      'Segundo semestre del próximo curso';

  @override
  String get createSubjectSemFirstPrevYear =>
      'Primer semestre del curso anterior';

  @override
  String get createSubjectSemSecondPrevYear =>
      'Segundo semestre del curso anterior';

  @override
  String createSubjectSemFirstOfYear(String year) {
    return 'Primer semestre $year';
  }

  @override
  String createSubjectSemSecondOfYear(String year) {
    return 'Segundo semestre $year';
  }

  @override
  String get createSubjectYearThis => 'Este curso académico';

  @override
  String get createSubjectYearNext => 'Próximo curso académico';

  @override
  String get createSubjectYearPrev => 'Curso académico anterior';

  @override
  String createSubjectYearOfYear(String year) {
    return 'Curso académico $year';
  }

  @override
  String get calendarLegendReminder => 'Recordatorio';

  @override
  String get calendarAddReminder => 'Añadir recordatorio';

  @override
  String get calendarRemindersSection => 'Recordatorios';

  @override
  String get calendarActivitiesSection => 'Actividades';

  @override
  String get reminderCreateTitle => 'Nuevo recordatorio';

  @override
  String get reminderEditTitle => 'Editar recordatorio';

  @override
  String get reminderFieldTitleLabel => 'Título';

  @override
  String get reminderFieldTitleHint =>
      'Ej., Traer bata de laboratorio o repasar tema 3';

  @override
  String get reminderFieldTitleRequired => 'Introduce un título';

  @override
  String get reminderFieldSubjectLabel => 'Asignatura (opcional)';

  @override
  String get reminderNoSubject => 'Sin asignatura';

  @override
  String get reminderFieldDateLabel => 'Fecha';

  @override
  String get reminderDeleteTitle => '¿Eliminar recordatorio?';

  @override
  String get reminderDeleteBody =>
      'Se eliminará este recordatorio y su notificación programada.';

  @override
  String get reminderBadgeLabel => 'Recordatorio';

  @override
  String get reminderNotifOneDayBefore => 'Aviso 1 día antes';

  @override
  String reminderAlertDayBeforeAt(String time) {
    return 'Aviso el día antes, $time';
  }

  @override
  String reminderAlertSameDayAt(String time) {
    return 'Aviso hoy, $time';
  }

  @override
  String get settingsDebugReminderTitle => 'Recordatorio (1 día antes)';

  @override
  String get settingsDebugReminderSub =>
      'Simula la alerta de recordatorio 1 día antes';

  @override
  String get settingsDebugReminderSameDayTitle => 'Recordatorio (mismo día)';

  @override
  String get settingsDebugReminderSameDaySub =>
      'Simula la alerta del mismo día (sustituye a la del día anterior)';

  @override
  String reminderUndoDeleted(String title) {
    return 'Recordatorio \"$title\" eliminado';
  }

  @override
  String get settingsReminderHourTitle => 'Hora de los recordatorios';

  @override
  String get settingsReminderHourSub =>
      'Hora para los avisos del calendario (1 día antes y el mismo día)';

  @override
  String get settingsReminderHourDialogTitle => 'Selecciona la hora de aviso';

  @override
  String get localCastTooltip => 'Local Cast';

  @override
  String get localCastTitle => 'Local Cast';

  @override
  String get localCastSubtitle =>
      'Controla tu sesión desde un navegador en la misma Wi-Fi';

  @override
  String get localCastStartBtn => 'Iniciar Local Cast';

  @override
  String get localCastStopBtn => 'Detener Local Cast';

  @override
  String get localCastInactiveDesc =>
      'Crea un panel web sin internet en tu red Wi-Fi local. Solo los dispositivos vinculados con tu PIN de 3 dígitos podrán conectarse.';

  @override
  String get localCastUrlLabel => 'DIRECCIÓN WEB (MISMA WI-FI)';

  @override
  String get localCastCopyUrlTooltip => 'Copiar dirección';

  @override
  String get localCastUrlCopied =>
      'Dirección de Local Cast copiada al portapapeles';

  @override
  String get localCastPinLabel => 'PIN DE VINCULACIÓN';

  @override
  String get localCastRotatePinTooltip => 'Nuevo PIN y revocar dispositivos';

  @override
  String localCastPairedDevicesLabel(int count) {
    return 'DISPOSITIVOS VINCULADOS ($count)';
  }

  @override
  String get localCastNoDevicesYet =>
      'Abre la dirección superior en un navegador e introduce el PIN para vincular.';

  @override
  String get localCastConnectedBadge => 'Conectado';

  @override
  String get localCastOfflineBadge => 'Desconectado';

  @override
  String get localCastReconnectingBadge => 'Reconectando…';

  @override
  String get localCastRevokeTooltip => 'Desvincular dispositivo';

  @override
  String get localCastNoWifiError =>
      'Conéctate a una red Wi-Fi local para iniciar Local Cast.';

  @override
  String get localCastStartError =>
      'No se pudo iniciar el servidor Local Cast en este dispositivo.';

  @override
  String get settingsMuteLocalCastTitle =>
      'Silenciar sonidos del móvil en Local Cast';

  @override
  String get settingsMuteLocalCastSub =>
      'Desactiva todas las alertas de audio en el teléfono mientras Local Cast esté activo para que suenen solo en el ordenador';

  @override
  String get goalAchievedDialogTitle => '¡Meta de estudio alcanzada!';

  @override
  String goalAchievedDialogBody(String goal, String title) {
    return 'Has alcanzado la meta de estudio de $goal para \"$title\". ¿Quieres marcar esta actividad como completada?';
  }

  @override
  String get goalAchievedKeepPendingBtn => 'Mantener pendiente';

  @override
  String get goalAchievedMarkCompletedBtn => 'Marcar como completada';

  @override
  String get settingsDevSection => 'Desarrollador y apoyo';

  @override
  String get settingsDevBio =>
      'Soy un apasionado de la programación al que le encanta transformar ideas en proyectos reales, experimentar y aprender.';

  @override
  String get settingsDevBadgeIndie => 'Desarrollador indie';

  @override
  String get settingsDevPillarFree => '100% gratis';

  @override
  String get settingsDevPillarNoAds => 'Sin anuncios';

  @override
  String get settingsDevPillarOffline => '100% offline';

  @override
  String get settingsDevSupportPitch =>
      'Si Have to Study te ayuda a concentrarte y llevar tus estudios al día, invitarme a un café me ayuda directamente a seguir creando nuevas ideas y mejoras.';

  @override
  String get settingsDevBuyMeACoffee => 'Invítame a un café';

  @override
  String get settingsDevCopyLinkBtn => 'Copiar enlace';

  @override
  String get settingsDevCopiedBtn => 'Copiado';

  @override
  String get settingsDevLinkCopied =>
      'Enlace copiado: buymeacoffee.com/david2357';

  @override
  String get settingsSpecialThanksSection => 'Agradecimientos especiales';

  @override
  String get settingsSpecialThanksPescaleragSub =>
      'Por el diseño y la presentación visual de las capturas de Google Play Store.';

  @override
  String get settingsSpecialThanksPortfolioBtn => 'Ver portfolio';

  @override
  String get settingsSpecialThanksLinkCopied =>
      'Enlace copiado: design.pescalerag.com';

  @override
  String get settingsDevExternalHint =>
      'Abre buymeacoffee.com/david2357 en tu navegador';

  @override
  String get profileSupportBannerTitle => '¿Te ayuda Have to Study?';

  @override
  String get profileSupportBannerSub =>
      'Creada por mí de forma independiente · Gratis y sin anuncios';

  @override
  String get profileSupportSheetTitle => 'Apoya Have to Study';

  @override
  String get settingsFeedbackTileTitle => 'Enviar comentarios o reportar fallo';

  @override
  String get settingsFeedbackTileSub =>
      'Reporta errores, sugiere mejoras o envía comentarios por correo';

  @override
  String get feedbackScreenTitle => 'Enviar comentarios';

  @override
  String get feedbackScreenSubtitle =>
      'Ayuda a mejorar Have to Study reportando un fallo o compartiendo una sugerencia.';

  @override
  String get feedbackCategoryLabel => 'Tipo de mensaje';

  @override
  String get feedbackTypeBug => 'Fallo';

  @override
  String get feedbackTypeSuggestion => 'Mejora';

  @override
  String get feedbackTypeOther => 'Otro';

  @override
  String get feedbackEmailTagBug => 'Reporte de fallo';

  @override
  String get feedbackEmailTagSuggestion => 'Sugerencia de mejora';

  @override
  String get feedbackEmailTagOther => 'Otro comentario';

  @override
  String get feedbackAttachedErrorTitle => 'Diagnóstico de error adjunto';

  @override
  String feedbackAttachedErrorSub(String code) {
    return 'Los detalles técnicos de $code ya están rellenados abajo. Puedes añadir qué estabas haciendo.';
  }

  @override
  String get feedbackSubjectLabel => 'Asunto';

  @override
  String get feedbackSubjectHintBug => 'Resume brevemente qué falló...';

  @override
  String get feedbackSubjectHintSuggestion =>
      '¿Qué te gustaría mejorar o añadir?';

  @override
  String get feedbackSubjectHintOther => '¿Sobre qué trata tu comentario?';

  @override
  String get feedbackSubjectRequired => 'Introduce un asunto.';

  @override
  String get feedbackDescriptionLabel => 'Descripción detallada';

  @override
  String get feedbackDescriptionHintBug =>
      'Explica qué ocurrió y los pasos para reproducirlo...';

  @override
  String get feedbackDescriptionHintSuggestion =>
      'Cuéntanos tu idea y cómo ayudaría en tu estudio...';

  @override
  String get feedbackDescriptionHintOther =>
      'Escribe tu mensaje con detalle...';

  @override
  String get feedbackDescriptionRequired => 'Introduce una descripción.';

  @override
  String feedbackErrorPrefillPrompt(String summary) {
    return 'Qué estaba haciendo cuando ocurrió:\n\n\n--- Diagnóstico del error ---\n$summary';
  }

  @override
  String get feedbackEmailLabel => 'Correo de contacto (opcional)';

  @override
  String get feedbackEmailHint => 'tu@correo.com';

  @override
  String get feedbackEmailHelper =>
      'Opcional — indícalo solo si quieres recibir respuesta. No hace falta cuenta.';

  @override
  String get feedbackEmailInvalid =>
      'Introduce un correo válido o deja este campo vacío.';

  @override
  String get feedbackTechInfoTitle =>
      'Información técnica incluida en el correo';

  @override
  String get feedbackTechInfoRecipient => 'Destinatario';

  @override
  String get feedbackTechInfoAppVersion => 'Versión de la app';

  @override
  String get feedbackTechInfoPlatform => 'Plataforma';

  @override
  String get feedbackTechInfoOsVersion => 'Versión del sistema';

  @override
  String get feedbackPrivacyNotice =>
      'No se envía nada automáticamente. Al pulsar abajo se abrirá tu aplicación de correo con un borrador preparado para que lo revises y lo envíes tú mismo. No se recopilan datos de estudio ni información sensible.';

  @override
  String get feedbackSubmitBtn => 'Abrir en mi app de correo';

  @override
  String get feedbackEmailBodyCategory => 'Tipo';

  @override
  String get feedbackEmailBodySubject => 'Asunto';

  @override
  String get feedbackEmailBodyReplyEmail => 'Correo de respuesta';

  @override
  String get feedbackEmailBodyDescription => 'Descripción';

  @override
  String get feedbackEmailBodyTechHeader => 'Información técnica';

  @override
  String get feedbackEmailOpenedSnack =>
      'Borrador abierto en tu aplicación de correo. Envíalo cuando quieras.';

  @override
  String feedbackFallbackShareSnack(String email) {
    return 'No se pudo abrir una app de correo directamente. Elige una aplicación para enviar tu mensaje a $email.';
  }

  @override
  String feedbackFallbackCopiedSnack(String email) {
    return 'No hay aplicación de correo disponible. Mensaje copiado al portapapeles (enviar a $email).';
  }

  @override
  String sessionEstFinishRunning(String time) {
    return 'Termina a las $time';
  }

  @override
  String sessionEstFinishPaused(String time) {
    return 'Termina a las $time si reanudas ahora';
  }

  @override
  String sessionEstFinishIdle(String time) {
    return 'Termina a las $time si empiezas ahora';
  }

  @override
  String sessionUnboundedStartedAt(String time) {
    return 'Empezado a las $time';
  }

  @override
  String get sessionUnboundedNotStarted => 'Sin iniciar';

  @override
  String get statsRecordSingleDayTitle => 'Récord en un día';

  @override
  String statsRecordSingleDaySub(String date) {
    return 'Logrado el $date';
  }

  @override
  String get statsBestWeekdayTitle => 'Día más productivo';

  @override
  String get statsWorstWeekdayTitle => 'Día menos productivo';

  @override
  String statsBestWeekdaySub(String duration) {
    return '$duration de media';
  }

  @override
  String get statsMostStudiedHourTitle => 'Hora más frecuente';

  @override
  String statsMostStudiedHourSub(int percent) {
    return 'Estudiado el $percent% de días';
  }

  @override
  String get statsSubjectRankingTitle => 'Ranking de asignaturas';

  @override
  String get statsSubjectRankingSub =>
      'Tiempo total acumulado en cada asignatura';

  @override
  String statsSubjectRankingCountChip(int count) {
    return '$count asignaturas';
  }

  @override
  String get statsSubjectRankingEmptyTitle => 'Aún no hay ranking disponible';

  @override
  String get statsSubjectRankingEmptyDesc =>
      'Completa sesiones de estudio en tus asignaturas para formar tu podio histórico.';

  @override
  String statsSubjectRankingShowMore(int count) {
    return 'Mostrar $count más';
  }

  @override
  String get statsSubjectRankingShowLess => 'Ocultar resto del ranking';

  @override
  String get statsSubjectRankingCollapseShort => 'Ocultar';

  @override
  String statsDailyAvgSinceSub(String date) {
    return 'Desde el $date';
  }
}
