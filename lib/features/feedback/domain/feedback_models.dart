import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/errors/app_error_models.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/support_developer_card.dart';

/// Categories available in the local feedback submission form.
enum FeedbackType {
  bug,
  suggestion,
  other;

  IconData get icon {
    switch (this) {
      case FeedbackType.bug:
        return Icons.bug_report_outlined;
      case FeedbackType.suggestion:
        return Icons.lightbulb_outline_rounded;
      case FeedbackType.other:
        return Icons.chat_bubble_outline_rounded;
    }
  }

  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case FeedbackType.bug:
        return l10n.feedbackTypeBug;
      case FeedbackType.suggestion:
        return l10n.feedbackTypeSuggestion;
      case FeedbackType.other:
        return l10n.feedbackTypeOther;
    }
  }

  String localizedEmailTag(AppLocalizations l10n) {
    switch (this) {
      case FeedbackType.bug:
        return l10n.feedbackEmailTagBug;
      case FeedbackType.suggestion:
        return l10n.feedbackEmailTagSuggestion;
      case FeedbackType.other:
        return l10n.feedbackEmailTagOther;
    }
  }

  String subjectHint(AppLocalizations l10n) {
    switch (this) {
      case FeedbackType.bug:
        return l10n.feedbackSubjectHintBug;
      case FeedbackType.suggestion:
        return l10n.feedbackSubjectHintSuggestion;
      case FeedbackType.other:
        return l10n.feedbackSubjectHintOther;
    }
  }

  String descriptionHint(AppLocalizations l10n) {
    switch (this) {
      case FeedbackType.bug:
        return l10n.feedbackDescriptionHintBug;
      case FeedbackType.suggestion:
        return l10n.feedbackDescriptionHintSuggestion;
      case FeedbackType.other:
        return l10n.feedbackDescriptionHintOther;
    }
  }
}

/// Minimal, privacy-safe technical metadata included transparently with feedback.
///
/// Never includes device identifiers, user names, IP addresses, or study data.
class FeedbackTechnicalMetadata {
  static const String currentAppVersion = '1.2.1+4';

  final String appVersion;
  final String platform;
  final String osVersion;

  const FeedbackTechnicalMetadata({
    required this.appVersion,
    required this.platform,
    required this.osVersion,
  });

  factory FeedbackTechnicalMetadata.detect({
    String appVersion = currentAppVersion,
  }) {
    if (kIsWeb) {
      return FeedbackTechnicalMetadata(
        appVersion: appVersion,
        platform: 'Web',
        osVersion: 'Browser',
      );
    }
    return FeedbackTechnicalMetadata(
      appVersion: appVersion,
      platform: formatPlatformName(Platform.operatingSystem),
      osVersion: sanitizeOsVersion(Platform.operatingSystemVersion),
    );
  }

  static String formatPlatformName(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'android':
        return 'Android';
      case 'ios':
        return 'iOS';
      case 'windows':
        return 'Windows';
      case 'macos':
        return 'macOS';
      case 'linux':
        return 'Linux';
      default:
        final trimmed = raw.trim();
        return trimmed.isEmpty ? 'Unknown' : trimmed;
    }
  }

  /// Strips quotes, file paths, kernel build-host suffixes, and excessive length
  /// so only the clean OS version identifier is shared.
  static String sanitizeOsVersion(String raw) {
    var cleaned = raw
        .replaceAll('"', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return 'Unknown';

    // Strip Darwin/Linux kernel build paths or user@host fragments after ';'.
    final semicolonIdx = cleaned.indexOf(';');
    if (semicolonIdx > 0) {
      cleaned = cleaned.substring(0, semicolonIdx).trim();
    }

    // Remove any accidental filesystem path tokens (/Users/..., C:\...).
    cleaned = cleaned
        .replaceAll(RegExp(r'[A-Za-z]:\\[^\s]+'), '[path]')
        .replaceAll(RegExp(r'/(?:Users|home)/[^\s]+'), '[path]')
        .trim();

    if (cleaned.length > 72) {
      cleaned = '${cleaned.substring(0, 72).trimRight()}…';
    }
    return cleaned;
  }
}

/// Validated, immutable feedback payload ready to be formatted into an email draft.
class FeedbackSubmission {
  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$',
  );

  final FeedbackType type;
  final String subject;
  final String description;
  final String? replyEmail;
  final FeedbackTechnicalMetadata metadata;

  const FeedbackSubmission({
    required this.type,
    required this.subject,
    required this.description,
    required this.metadata,
    this.replyEmail,
  });

  /// Follow-up email is strictly optional: blank values are valid.
  static bool isValidOptionalEmail(String? raw) {
    if (raw == null) return true;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return true;
    if (trimmed.length > 254) return false;
    return _emailPattern.hasMatch(trimmed);
  }

  /// Pre-fills initial subject and description from an [AppErrorReport].
  static ({String subject, String description}) prefillFromErrorReport(
    AppErrorReport report,
    AppLocalizations l10n,
  ) {
    final localized = report.errorCode.localized(l10n);
    final subject = '${localized.title} (${report.fullCode})';
    final description = l10n.feedbackErrorPrefillPrompt(
      report.toSupportSummary(
        appVersion: FeedbackTechnicalMetadata.currentAppVersion,
        l10n: l10n,
      ),
    );
    return (subject: subject, description: description);
  }

  String buildEmailSubject(AppLocalizations l10n) {
    return '[Have to Study · ${type.localizedEmailTag(l10n)}] ${subject.trim()}';
  }

  String buildEmailBody(AppLocalizations l10n) {
    final cleanReply = replyEmail?.trim() ?? '';
    final lines = <String>[
      '${l10n.feedbackEmailBodyCategory}: ${type.localizedEmailTag(l10n)}',
      '${l10n.feedbackEmailBodySubject}: ${subject.trim()}',
      if (cleanReply.isNotEmpty)
        '${l10n.feedbackEmailBodyReplyEmail}: $cleanReply',
      '',
      '${l10n.feedbackEmailBodyDescription}:',
      description.trim(),
      '',
      '----------------------------------------',
      '${l10n.feedbackEmailBodyTechHeader}:',
      '- ${l10n.feedbackTechInfoAppVersion}: ${metadata.appVersion}',
      '- ${l10n.feedbackTechInfoPlatform}: ${metadata.platform}',
      '- ${l10n.feedbackTechInfoOsVersion}: ${metadata.osVersion}',
    ];
    return lines.join('\n');
  }

  /// Builds an RFC-6068 compliant `mailto:` URI using `%20` percent-encoding
  /// (via [Uri.encodeComponent]) so spaces never render as `+` in mobile mail apps.
  Uri buildMailtoUri({
    required AppLocalizations l10n,
    String recipient = DeveloperSupportInfo.supportEmail,
  }) {
    final emailSubject = buildEmailSubject(l10n);
    final crlfBody = buildEmailBody(l10n)
        .replaceAll('\r\n', '\n')
        .replaceAll('\n', '\r\n');
    final encodedSubject = Uri.encodeComponent(emailSubject);
    final encodedBody = Uri.encodeComponent(crlfBody);
    return Uri.parse(
      'mailto:$recipient?subject=$encodedSubject&body=$encodedBody',
    );
  }

  /// Plain-text fallback payload for `share_plus` or clipboard when no email client
  /// is configured on the device. Preserves the support email address explicitly.
  String buildShareFallbackText({
    required AppLocalizations l10n,
    String recipient = DeveloperSupportInfo.supportEmail,
  }) {
    return [
      '${l10n.feedbackTechInfoRecipient}: $recipient',
      buildEmailBody(l10n),
    ].join('\n');
  }
}
