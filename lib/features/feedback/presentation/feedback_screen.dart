import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/errors/app_error_models.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../domain/feedback_models.dart';

/// Native local-only feedback form for reporting bugs, suggesting improvements,
/// or sending general feedback via the user's own email client (`mailto:`)
/// with a graceful `share_plus` fallback.
class FeedbackScreen extends StatefulWidget {
  final FeedbackType initialType;
  final AppErrorReport? errorReport;
  final String? initialSubject;
  final String? initialDescription;
  final FeedbackService? feedbackService;
  final FeedbackTechnicalMetadata? technicalMetadata;

  const FeedbackScreen({
    super.key,
    this.initialType = FeedbackType.bug,
    this.errorReport,
    this.initialSubject,
    this.initialDescription,
    this.feedbackService,
    this.technicalMetadata,
  });

  /// Pushes [FeedbackScreen] on the root navigator so it works identically
  /// from regular screens (e.g. Settings) and from modal dialogs ([AppErrorModal]).
  static Future<void> open(
    BuildContext context, {
    FeedbackType initialType = FeedbackType.bug,
    AppErrorReport? errorReport,
    FeedbackService? feedbackService,
    FeedbackTechnicalMetadata? technicalMetadata,
  }) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (_) => FeedbackScreen(
          initialType: errorReport != null ? FeedbackType.bug : initialType,
          errorReport: errorReport,
          feedbackService: feedbackService,
          technicalMetadata: technicalMetadata,
        ),
      ),
    );
  }

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _subjectController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _emailController;
  late final FeedbackTechnicalMetadata _metadata;
  late final FeedbackService _service;

  late FeedbackType _selectedType;
  bool _didInitializePrefill = false;
  bool _hasAttemptedSubmit = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedType =
        widget.errorReport != null ? FeedbackType.bug : widget.initialType;
    _subjectController = TextEditingController(text: widget.initialSubject ?? '');
    _descriptionController =
        TextEditingController(text: widget.initialDescription ?? '');
    _emailController = TextEditingController();
    _metadata = widget.technicalMetadata ?? FeedbackTechnicalMetadata.detect();
    _service = widget.feedbackService ?? FeedbackService();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitializePrefill) {
      _didInitializePrefill = true;
      final report = widget.errorReport;
      if (report != null) {
        final prefill = FeedbackSubmission.prefillFromErrorReport(
          report,
          context.l10n,
        );
        if (_subjectController.text.isEmpty) {
          _subjectController.text = prefill.subject;
        }
        if (_descriptionController.text.isEmpty) {
          _descriptionController.text = prefill.description;
          final firstBreak = prefill.description.indexOf('\n');
          if (firstBreak >= 0 && firstBreak + 1 <= prefill.description.length) {
            _descriptionController.selection = TextSelection.collapsed(
              offset: firstBreak + 1,
            );
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _hasAttemptedSubmit = true;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _isSubmitting = true;
    });

    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final submission = FeedbackSubmission(
      type: _selectedType,
      subject: _subjectController.text.trim(),
      description: _descriptionController.text.trim(),
      replyEmail: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      metadata: _metadata,
    );

    try {
      final result = await _service.submit(
        submission: submission,
        l10n: l10n,
      );
      if (!mounted) return;

      final snackMessage = switch (result) {
        FeedbackDeliveryResult.openedEmailClient =>
          l10n.feedbackEmailOpenedSnack,
        FeedbackDeliveryResult.openedShareFallback =>
          l10n.feedbackFallbackShareSnack(FeedbackService.supportEmail),
        FeedbackDeliveryResult.copiedToClipboard =>
          l10n.feedbackFallbackCopiedSnack(FeedbackService.supportEmail),
      };

      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(snackMessage),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  InputDecoration _inputDecoration({
    required AppColorTheme colors,
    required String hintText,
    IconData? prefixIcon,
    String? helperText,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: colors.textMuted, fontSize: 13.5),
      helperText: helperText,
      helperMaxLines: 3,
      helperStyle: TextStyle(
        color: colors.textSecondary,
        fontSize: 11.5,
        height: 1.35,
      ),
      errorMaxLines: 2,
      filled: true,
      fillColor: colors.surfaceVariant,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 19, color: colors.textMuted)
          : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: AppColors.dangerAdaptive(colors.isDark),
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: AppColors.dangerAdaptive(colors.isDark),
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final report = widget.errorReport;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: l10n.commonClose,
          icon: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.feedbackScreenTitle,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 580,
          child: Form(
            key: _formKey,
            autovalidateMode: _hasAttemptedSubmit
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                  Text(
                    l10n.feedbackScreenSubtitle,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: colors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  if (report != null) ...[
                    const SizedBox(height: 14),
                    _AttachedErrorBanner(report: report),
                  ],
                  const SizedBox(height: 18),

                  // 1. Category selector
                  Text(
                    l10n.feedbackCategoryLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppSegmentedControl<FeedbackType>(
                    selected: _selectedType,
                    onChanged: (next) {
                      setState(() {
                        _selectedType = next;
                      });
                    },
                    segments: [
                      for (final type in FeedbackType.values)
                        AppSegment<FeedbackType>(
                          value: type,
                          label: type.localizedLabel(l10n),
                          icon: type.icon,
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 2. Main form card (Subject, Description, Optional Email)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel(
                          label: l10n.feedbackSubjectLabel,
                          isRequired: true,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: const ValueKey('feedback_subject_field'),
                          controller: _subjectController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.sentences,
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: _inputDecoration(
                            colors: colors,
                            hintText: _selectedType.subjectHint(l10n),
                            prefixIcon: Icons.short_text_rounded,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.feedbackSubjectRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        _FieldLabel(
                          label: l10n.feedbackDescriptionLabel,
                          isRequired: true,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: const ValueKey('feedback_description_field'),
                          controller: _descriptionController,
                          minLines: 5,
                          maxLines: 10,
                          keyboardType: TextInputType.multiline,
                          textCapitalization: TextCapitalization.sentences,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: colors.textPrimary,
                            height: 1.45,
                          ),
                          decoration: _inputDecoration(
                            colors: colors,
                            hintText: _selectedType.descriptionHint(l10n),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.feedbackDescriptionRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        _FieldLabel(
                          label: l10n.feedbackEmailLabel,
                          isRequired: false,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: const ValueKey('feedback_email_field'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          autocorrect: false,
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.textPrimary,
                          ),
                          decoration: _inputDecoration(
                            colors: colors,
                            hintText: l10n.feedbackEmailHint,
                            prefixIcon: Icons.alternate_email_rounded,
                            helperText: l10n.feedbackEmailHelper,
                          ),
                          validator: (value) {
                            if (!FeedbackSubmission.isValidOptionalEmail(
                              value,
                            )) {
                              return l10n.feedbackEmailInvalid;
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Transparent Technical Metadata & Local Privacy Notice
                  _TechnicalInfoPreviewCard(metadata: _metadata),
                ],
              ),
            ),
          ),
          // 4. Pinned Submit CTA (always visible; opens user's email client)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              color: colors.background,
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const ValueKey('feedback_submit_button'),
                onPressed: _isSubmitting ? null : _handleSubmit,
                icon: const Icon(Icons.mail_outline_rounded, size: 19),
                label: Text(
                  l10n.feedbackSubmitBtn,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final bool isRequired;

  const _FieldLabel({
    required this.label,
    required this.isRequired,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ),
        if (isRequired) ...[
          const SizedBox(width: 4),
          Text(
            '*',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryAdaptive(colors.isDark),
            ),
          ),
        ],
      ],
    );
  }
}

class _AttachedErrorBanner extends StatelessWidget {
  final AppErrorReport report;

  const _AttachedErrorBanner({required this.report});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final isWarn = report.errorCode.severity == AppErrorSeverity.warning;
    final accent = isWarn
        ? AppColors.warningAdaptive(colors.isDark)
        : AppColors.dangerAdaptive(colors.isDark);
    final bgTint = isWarn
        ? (colors.isDark
            ? AppColors.warning.withValues(alpha: 0.16)
            : AppColors.warningLight)
        : (colors.isDark
            ? AppColors.danger.withValues(alpha: 0.16)
            : AppColors.dangerLight);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: bgTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.bug_report_outlined,
                      size: 16,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.feedbackAttachedErrorTitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              AppChip(
                label: report.fullCode,
                variant: isWarn ? AppChipVariant.warning : AppChipVariant.error,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                textStyle: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.feedbackAttachedErrorSub(report.fullCode),
            style: TextStyle(
              fontSize: 12,
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _TechnicalInfoPreviewCard extends StatelessWidget {
  final FeedbackTechnicalMetadata metadata;

  const _TechnicalInfoPreviewCard({required this.metadata});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final tealAccent = AppColors.tealAdaptive(colors.isDark);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 17,
                color: AppColors.infoAdaptive(colors.isDark),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.feedbackTechInfoTitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _TechMetadataRow(
            label: l10n.feedbackTechInfoRecipient,
            value: FeedbackService.supportEmail,
          ),
          _TechMetadataRow(
            label: l10n.feedbackTechInfoAppVersion,
            value: metadata.appVersion,
          ),
          _TechMetadataRow(
            label: l10n.feedbackTechInfoPlatform,
            value: metadata.platform,
          ),
          _TechMetadataRow(
            label: l10n.feedbackTechInfoOsVersion,
            value: metadata.osVersion,
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.shield_outlined,
                size: 16,
                color: tealAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.feedbackPrivacyNotice,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TechMetadataRow extends StatelessWidget {
  final String label;
  final String value;

  const _TechMetadataRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            flex: 4,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
