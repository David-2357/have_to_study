import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'core/providers.dart';
import 'data/database/app_database.dart';
import 'data/database/daos/subjects_dao.dart';
import 'data/database/daos/academic_events_dao.dart';
import 'data/database/daos/focus_sessions_dao.dart';
import 'data/database/daos/pomodoro_dao.dart';
import 'data/database/daos/profile_dao.dart';
import 'data/database/daos/reminders_dao.dart';
import 'data/demo/demo_data_seeder.dart';
import 'app/router.dart';
import 'core/errors/app_error_models.dart';
import 'core/services/error_reporter_service.dart';
import 'core/services/home_widget_service.dart';
import 'features/settings/domain/settings_models.dart';
import 'core/services/notification_service.dart';
import 'l10n/l10n.dart';
import 'shared/widgets/activity_goal_achieved_dialog.dart';
import 'shared/widgets/app_error_modal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ErrorReporterService().initialize();

  // Manejadores globales de errores clasificados con códigos de soporte HTS-*
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    final ignoreModal =
        ErrorReporterService().shouldIgnoreGlobalFlutterError(details);
    ErrorReporterService().recordError(
      details.exception,
      details.stack,
      fallbackCode: AppErrorCode.ui901,
      requestGlobalModal: !ignoreModal,
    );
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    ErrorReporterService().recordError(
      error,
      stack,
      fallbackCode: AppErrorCode.sys902,
      requestGlobalModal: true,
    );
    return true;
  };

  if (kReleaseMode) {
    ErrorWidget.builder = (FlutterErrorDetails details) {
      final report = AppErrorCatalog.classify(
        details.exception,
        details.stack,
        fallbackCode: AppErrorCode.ui901,
      );
      final l10n = appLocalizationsForCode();
      return Material(
        color: Colors.transparent,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  report.errorCode.localized(l10n).title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.errorFallbackWidgetTitle(report.fullCode),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    };
  }

  // Modo pantalla completa de borde a borde (requerido en Android 15/16+)
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Inicializar canales de notificaciones locales sin bloquear el arranque con diálogos del sistema
  await NotificationService().initialize();

  // Inicializar localización para fechas y calendarios en idiomas soportados
  await initializeDateFormatting('es', null);
  await initializeDateFormatting('en', null);

  // Comprobar estado del asistente de bienvenida (Onboarding)
  final prefs = await SharedPreferences.getInstance();
  final hasCompletedOnboarding = prefs.getBool('has_completed_onboarding') ?? false;

  // Inicializar Base de Datos Drift/SQLite relacional
  final db = AppDatabase();

  const bool seedDemoOnLaunch = bool.fromEnvironment('SEED_DEMO');
  const String seedDemoLang =
      String.fromEnvironment('SEED_DEMO_LANG', defaultValue: 'es');
  if (kDebugMode && seedDemoOnLaunch) {
    await DemoDataSeeder.seedDatabase(db, languageCode: seedDemoLang);
  } else if (!hasCompletedOnboarding) {
    // Si aún no ha completado el asistente, garantizar que la base de datos empiece completamente limpia
    await db.clearAllData();
  }

  // DAOs
  final subjectsDao = SubjectsDao(db);
  final eventsDao = AcademicEventsDao(db);
  final sessionsDao = FocusSessionsDao(db);
  final pomodoroDao = PomodoroDao(db);
  final profileDao = ProfileDao(db);
  final remindersDao = RemindersDao(db);

  // Carga inicial y recuperación determinista del Pomodoro
  final initialSubjects = await subjectsDao.getAllSubjects();
  final initialEvents = await eventsDao.getAllEvents();
  final initialReminders = await remindersDao.getAllReminders();
  final initialSessions = await sessionsDao.getAllSessions();
  final initialPomodoroState = await pomodoroDao.getStateWithDeterministicRecovery();
  final initialUnboundedState = await pomodoroDao.getUnboundedStateWithRecovery();
  final initialSettings = await pomodoroDao.getSettings();
  NotificationService().setLanguageCode(initialSettings.languageCode);
  final initialProfile = await profileDao.getProfile();

  final router = createAppRouter(
    initialLocation: '/splash',
  );

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      subjectsProvider.overrideWith(
        (ref) => SubjectsNotifier(subjectsDao, initialSubjects, ref),
      ),
      academicEventsProvider.overrideWith(
        (ref) => AcademicEventsNotifier(eventsDao, initialEvents, ref),
      ),
      remindersProvider.overrideWith(
        (ref) => RemindersNotifier(remindersDao, initialReminders, ref),
      ),
      focusSessionsProvider.overrideWith(
        (ref) => FocusSessionsNotifier(sessionsDao, initialSessions, ref),
      ),
      pomodoroProvider.overrideWith(
        (ref) => PomodoroNotifier(pomodoroDao, ref, initialPomodoroState),
      ),
      unboundedSessionProvider.overrideWith(
        (ref) => UnboundedSessionNotifier(
          ref,
          dao: pomodoroDao,
          initial: initialUnboundedState,
        ),
      ),
      settingsProvider.overrideWith(
        (ref) => SettingsNotifier(pomodoroDao, initialSettings, ref),
      ),
      profileProvider.overrideWith(
        (ref) => ProfileNotifier(profileDao, initialProfile),
      ),
    ],
  );

  // Eagerly bootstrap all notification-owning notifiers so ongoing session
  // actions, timer state recovery, priority event alerts, unattended subject
  // alerts, and calendar reminder alarms stay reconciled with SQLite on boot.
  container.read(subjectsProvider);
  container.read(academicEventsProvider);
  container.read(remindersProvider);
  container.read(pomodoroProvider);
  container.read(unboundedSessionProvider);
  container.read(homeWidgetSyncProvider);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: HaveToStudyApp(router: router),
    ),
  );
}

class HaveToStudyApp extends ConsumerWidget {
  final GoRouter? router;

  const HaveToStudyApp({super.key, this.router});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final selectedLocale = ref.watch(selectedLocaleProvider);

    ThemeMode themeMode;
    switch (settings.themePreference) {
      case AppThemePreference.light:
        themeMode = ThemeMode.light;
        break;
      case AppThemePreference.dark:
        themeMode = ThemeMode.dark;
        break;
      case AppThemePreference.system:
        themeMode = ThemeMode.system;
        break;
    }

    final platformBrightness = View.of(context).platformDispatcher.platformBrightness;
    final isDark = settings.themePreference == AppThemePreference.dark ||
        (settings.themePreference == AppThemePreference.system && platformBrightness == Brightness.dark);
    final navBarColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    final systemOverlayStyle = SystemUiOverlayStyle(
      systemNavigationBarColor: navBarColor,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemStatusBarContrastEnforced: false,
    );
    SystemChrome.setSystemUIOverlayStyle(systemOverlayStyle);

    return MaterialApp.router(
      title: 'Have to Study',
      debugShowCheckedModeBanner: false,
      locale: selectedLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: resolveSupportedAppLocale,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router ?? appRouter,
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: systemOverlayStyle,
          child: GlobalErrorModalListener(
            navigatorKey: rootNavigatorKey,
            child: GlobalGoalAchievedListener(
              navigatorKey: rootNavigatorKey,
              child: child!,
            ),
          ),
        );
      },
    );
  }
}
