import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../errors/app_error_models.dart';

/// Servicio centralizado que clasifica errores, evita tormentas de modales duplicados
/// y mantiene un registro local (sin datos personales) de los últimos códigos para soporte Beta.
class ErrorReporterService {
  static final ErrorReporterService _instance =
      ErrorReporterService._internal();
  factory ErrorReporterService() => _instance;
  ErrorReporterService._internal();

  static const String prefsKeyHistory = 'hts_error_history_v1';
  static const int maxStoredReports = 15;
  static const Duration modalDedupeWindow = Duration(seconds: 3);

  final StreamController<AppErrorReport> _modalStreamController =
      StreamController<AppErrorReport>.broadcast();
  final StreamController<List<AppErrorReport>> _historyStreamController =
      StreamController<List<AppErrorReport>>.broadcast();

  final List<AppErrorReport> _recentReports = [];
  final Map<String, DateTime> _lastModalShownByCode = {};
  bool _isLoaded = false;

  /// Proveedor opcional de ruta actual inyectado por el router global.
  String? Function()? currentRouteResolver;

  Stream<AppErrorReport> get modalRequests => _modalStreamController.stream;
  Stream<List<AppErrorReport>> get historyUpdates =>
      _historyStreamController.stream;
  List<AppErrorReport> get recentReports => List.unmodifiable(_recentReports);

  Future<void> initialize() async {
    if (_isLoaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(prefsKeyHistory);
      if (rawList != null && rawList.isNotEmpty) {
        _recentReports.clear();
        for (final item in rawList) {
          try {
            final decoded = jsonDecode(item);
            if (decoded is Map<String, dynamic>) {
              _recentReports.add(AppErrorReport.fromJson(decoded));
            }
          } catch (_) {}
        }
      }
    } catch (_) {}
    _isLoaded = true;
    _historyStreamController.add(recentReports);
  }

  /// Determina si un `FlutterErrorDetails` es ruido benigno de layout/imagen en debug
  /// que no debe interrumpir al estudiante con un modal bloqueante.
  bool shouldIgnoreGlobalFlutterError(FlutterErrorDetails details) {
    if (details.silent) return true;
    final msg = details.exceptionAsString().toLowerCase();
    // Ignorar desbordamientos menores de píxeles o avisos visuales no fatales del framework
    if (msg.contains('a renderflex overflowed by') ||
        msg.contains('ink splashes may be invisible') ||
        msg.contains('unable to load asset') ||
        msg.contains('httpexception')) {
      return true;
    }
    return false;
  }

  /// Registra un error y devuelve su [AppErrorReport] con código `HTS-*`.
  /// Si [requestGlobalModal] es `true`, solicita abrir el modal global (con deduplicación).
  AppErrorReport recordError(
    Object error,
    StackTrace? stackTrace, {
    AppErrorOrigin? origin,
    AppErrorCode? fallbackCode,
    String? route,
    bool requestGlobalModal = false,
  }) {
    final resolvedRoute = route ?? currentRouteResolver?.call();
    final report = AppErrorCatalog.classify(
      error,
      stackTrace,
      origin: origin,
      fallbackCode: fallbackCode,
      route: resolvedRoute,
    );

    debugPrint(
      '[ErrorReporter] ${report.fullCode} (${report.exceptionType} @ ${report.location}): $error',
    );

    _prependReport(report);

    if (requestGlobalModal && _shouldEmitModal(report.fullCode)) {
      _modalStreamController.add(report);
    }

    return report;
  }

  bool _shouldEmitModal(String fullCode) {
    final now = DateTime.now();
    final prev = _lastModalShownByCode[fullCode];
    if (prev != null && now.difference(prev) < modalDedupeWindow) {
      return false;
    }
    _lastModalShownByCode[fullCode] = now;
    return true;
  }

  void _prependReport(AppErrorReport report) {
    // Si el último reporte registrado hace <2s tiene exactamente el mismo código, evitar duplicar fila
    if (_recentReports.isNotEmpty) {
      final latest = _recentReports.first;
      if (latest.fullCode == report.fullCode &&
          report.occurredAt.difference(latest.occurredAt).inSeconds.abs() < 2) {
        return;
      }
    }

    _recentReports.insert(0, report);
    if (_recentReports.length > maxStoredReports) {
      _recentReports.removeRange(maxStoredReports, _recentReports.length);
    }
    _historyStreamController.add(recentReports);
    unawaited(_persistHistory());
  }

  Future<void> _persistHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final serialized =
          _recentReports.map((r) => jsonEncode(r.toJson())).toList();
      await prefs.setStringList(prefsKeyHistory, serialized);
    } catch (_) {}
  }

  Future<void> clearHistory() async {
    _recentReports.clear();
    _historyStreamController.add(const []);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(prefsKeyHistory);
    } catch (_) {}
  }
}

final errorReporterProvider = Provider<ErrorReporterService>((ref) {
  return ErrorReporterService();
});

final errorHistoryProvider =
    StreamProvider<List<AppErrorReport>>((ref) async* {
  final service = ref.watch(errorReporterProvider);
  yield service.recentReports;
  yield* service.historyUpdates;
});
