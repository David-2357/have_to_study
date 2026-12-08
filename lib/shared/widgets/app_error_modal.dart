import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/errors/app_error_models.dart';
import '../../core/services/error_reporter_service.dart';
import '../../core/theme/app_color_theme.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';

/// Modal reutilizable de incidencias y diagnóstico para Have to Study.
///
/// Sigue los principios de diseño y redacción UX de Impeccable:
/// - Sin etiquetas superfluas (eyebrows) encima del título ni bordes laterales de un solo lado.
/// - Jerarquía clara: 1. Qué falló, 2. Por qué y cómo recuperarse, 3. Código de soporte copiable.
/// - Divulgación progresiva de detalles técnicos libre de datos personales del estudiante.
class AppErrorModal extends StatefulWidget {
  final AppErrorReport report;
  final VoidCallback? onRetry;
  final String? retryLabel;

  const AppErrorModal({
    super.key,
    required this.report,
    this.onRetry,
    this.retryLabel,
  });

  /// Clasifica una excepción, la guarda en el historial local y muestra el modal.
  static Future<void> showFromException(
    BuildContext context,
    Object error,
    StackTrace? stackTrace, {
    AppErrorOrigin? origin,
    AppErrorCode? fallbackCode,
    VoidCallback? onRetry,
    String? retryLabel,
  }) {
    final report = ErrorReporterService().recordError(
      error,
      stackTrace,
      origin: origin,
      fallbackCode: fallbackCode,
      requestGlobalModal: false,
    );
    return show(
      context,
      report,
      onRetry: onRetry,
      retryLabel: retryLabel,
    );
  }

  /// Muestra el modal directamente a partir de un [AppErrorReport] ya construido.
  static Future<void> show(
    BuildContext context,
    AppErrorReport report, {
    VoidCallback? onRetry,
    String? retryLabel,
  }) {
    HapticFeedback.mediumImpact();
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AppErrorModal(
        report: report,
        onRetry: onRetry,
        retryLabel: retryLabel,
      ),
    );
  }

  @override
  State<AppErrorModal> createState() => _AppErrorModalState();
}

class _AppErrorModalState extends State<AppErrorModal> {
  bool _copiedCode = false;
  bool _copiedSummary = false;
  bool _detailsExpanded = false;
  Timer? _feedbackTimer;

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyCodeOnly() async {
    await Clipboard.setData(ClipboardData(text: widget.report.fullCode));
    HapticFeedback.lightImpact();
    if (!mounted) return;
    setState(() {
      _copiedCode = true;
      _copiedSummary = false;
    });
    _resetCopyFeedbackLater();
  }

  Future<void> _copyFullDiagnostic() async {
    await Clipboard.setData(
      ClipboardData(text: widget.report.toSupportSummary()),
    );
    HapticFeedback.lightImpact();
    if (!mounted) return;
    setState(() {
      _copiedSummary = true;
      _copiedCode = false;
    });
    _resetCopyFeedbackLater();
  }

  Future<void> _shareDiagnostic() async {
    HapticFeedback.lightImpact();
    final l10n = context.l10n;
    final summary = widget.report.toSupportSummary();
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: l10n.errorModalShareSubject(widget.report.fullCode),
          text: l10n.errorModalShareBody(summary),
        ),
      );
    } catch (_) {
      await _copyFullDiagnostic();
    }
  }

  void _resetCopyFeedbackLater() {
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _copiedCode = false;
        _copiedSummary = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final codeInfo = widget.report.errorCode;
    final localizedCode = codeInfo.localized(l10n);
    final isWarning = codeInfo.severity == AppErrorSeverity.warning;

    final Color accentColor = isWarning
        ? AppColors.warningAdaptive(colors.isDark)
        : AppColors.dangerAdaptive(colors.isDark);
    final Color badgeBg = isWarning
        ? (colors.isDark
            ? AppColors.warning.withValues(alpha: 0.20)
            : AppColors.warningLight)
        : (colors.isDark
            ? AppColors.danger.withValues(alpha: 0.20)
            : AppColors.dangerLight);
    final IconData statusIcon = isWarning
        ? Icons.warning_amber_rounded
        : Icons.error_outline_rounded;

    final Color successColor = AppColors.successAdaptive(colors.isDark);

    return Dialog(
      backgroundColor: colors.surface,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Semantics(
          liveRegion: true,
          namesRoute: true,
          label: localizedCode.title,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabecera fija: icono semántico + botón cerrar accesible (sin eyebrow sobre el título)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Icon(statusIcon, color: accentColor, size: 22),
                    ),
                    IconButton(
                      tooltip: l10n.errorModalCloseTooltip,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.textSecondary,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Cuerpo desplazable para pantallas apaisadas o zoom de texto al 200%
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Qué falló
                        Text(
                          localizedCode.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                            height: 1.25,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // 2. Por qué ocurrió + 3. Cómo recuperarse
                        Text(
                          '${localizedCode.message} ${localizedCode.recovery}',
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Bloque de código de soporte para Testers (Nivel 2 de superficie, borde completo)
                        Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.errorModalSupportCodeLabel,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: SelectableText(
                                    widget.report.fullCode,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                      letterSpacing: 0.3,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                TextButton.icon(
                                  onPressed: _copyCodeOnly,
                                  style: TextButton.styleFrom(
                                    foregroundColor: _copiedCode
                                        ? successColor
                                        : AppColors.primaryAdaptive(
                                            colors.isDark,
                                          ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    minimumSize: const Size(44, 38),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: Icon(
                                    _copiedCode
                                        ? Icons.check_rounded
                                        : Icons.copy_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _copiedCode ? l10n.errorModalCopied : l10n.errorModalCopy,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      Divider(height: 1, color: colors.border),

                      // Divulgación progresiva de metadatos técnicos
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(_detailsExpanded ? 0 : 14),
                          ),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _detailsExpanded = !_detailsExpanded;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _detailsExpanded
                                      ? l10n.errorModalHideDetails
                                      : l10n.errorModalShowDetails,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                Icon(
                                  _detailsExpanded
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                  size: 18,
                                  color: colors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      AnimatedCrossFade(
                        duration: disableMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        sizeCurve: Curves.easeOutCubic,
                        crossFadeState: _detailsExpanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _DiagnosticRow(
                                label: l10n.errorModalModule,
                                value:
                                    '${widget.report.origin.localizedLabel(l10n)} (${widget.report.origin.tag})',
                              ),
                              _DiagnosticRow(
                                label: l10n.errorModalException,
                                value: widget.report.exceptionType,
                              ),
                              _DiagnosticRow(
                                label: l10n.errorModalOrigin,
                                value: widget.report.location,
                              ),
                              _DiagnosticRow(
                                label: l10n.errorModalTime,
                                value: DateFormat('dd/MM/yyyy HH:mm:ss')
                                    .format(widget.report.occurredAt.toLocal()),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: _copyFullDiagnostic,
                                    icon: Icon(
                                      _copiedSummary
                                          ? Icons.check_rounded
                                          : Icons.assignment_outlined,
                                      size: 15,
                                    ),
                                    label: Text(
                                      _copiedSummary
                                          ? l10n.errorModalReportCopied
                                          : l10n.errorModalCopyReport,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: _copiedSummary
                                          ? successColor
                                          : colors.textPrimary,
                                      side: BorderSide(color: colors.border),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      minimumSize: const Size(0, 34),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _shareDiagnostic,
                                    icon: const Icon(
                                      Icons.ios_share_rounded,
                                      size: 15,
                                    ),
                                    label: Text(
                                      l10n.errorModalSendSupport,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: colors.textPrimary,
                                      side: BorderSide(color: colors.border),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      minimumSize: const Size(0, 34),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Botones principales siempre visibles al pie del modal
                Row(
                  children: [
                    if (widget.onRetry != null) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.textPrimary,
                            side: BorderSide(color: colors.border),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            l10n.commonClose,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            widget.onRetry?.call();
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(
                            widget.retryLabel ?? l10n.commonRetry,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _shareDiagnostic,
                          icon: const Icon(Icons.send_outlined, size: 16),
                          label: Text(
                            l10n.errorModalSendCode,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.textPrimary,
                            side: BorderSide(color: colors.border),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            l10n.commonGotIt,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DiagnosticRow extends StatelessWidget {
  final String label;
  final String value;

  const _DiagnosticRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 74,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: colors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11.5,
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Escucha incidencias globales capturadas por [ErrorReporterService] y presenta
/// [AppErrorModal] sobre el navegador raíz evitando superposición de diálogos.
class GlobalErrorModalListener extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  const GlobalErrorModalListener({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  @override
  State<GlobalErrorModalListener> createState() =>
      _GlobalErrorModalListenerState();
}

class _GlobalErrorModalListenerState extends State<GlobalErrorModalListener> {
  StreamSubscription<AppErrorReport>? _subscription;
  bool _isModalVisible = false;

  @override
  void initState() {
    super.initState();
    _subscription = ErrorReporterService().modalRequests.listen(_onErrorReport);
  }

  Future<void> _onErrorReport(AppErrorReport report) async {
    if (_isModalVisible || !mounted) return;
    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null || !navContext.mounted) return;

    _isModalVisible = true;
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final activeCtx = widget.navigatorKey.currentContext;
        if (activeCtx == null || !activeCtx.mounted) {
          _isModalVisible = false;
          return;
        }
        try {
          await AppErrorModal.show(activeCtx, report);
        } finally {
          _isModalVisible = false;
        }
      });
    } catch (_) {
      _isModalVisible = false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
