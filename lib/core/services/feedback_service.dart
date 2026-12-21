import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/feedback/domain/feedback_models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/support_developer_card.dart';

/// Outcome of opening the user-initiated feedback draft.
enum FeedbackDeliveryResult {
  /// Pre-filled `mailto:` draft opened in the device's email client.
  openedEmailClient,

  /// Email client could not be opened; system share sheet was presented via `share_plus`.
  openedShareFallback,

  /// Both email client and share sheet were unavailable; full report copied to clipboard.
  copiedToClipboard,
}

typedef MailtoLauncher = Future<bool> Function(Uri uri);
typedef FeedbackShareInvoker = Future<void> Function(ShareParams params);
typedef ClipboardWriter = Future<void> Function(String text);

/// Local-only feedback delivery service.
///
/// Never transmits anything in the background: prepares a pre-filled `mailto:`
/// draft in the user's email client so the user explicitly reviews and sends it,
/// with graceful `share_plus` and clipboard fallbacks.
class FeedbackService {
  static const String supportEmail = DeveloperSupportInfo.supportEmail;

  final MailtoLauncher _urlLauncher;
  final FeedbackShareInvoker _shareInvoker;
  final ClipboardWriter _clipboardWriter;

  FeedbackService({
    MailtoLauncher? urlLauncher,
    FeedbackShareInvoker? shareInvoker,
    ClipboardWriter? clipboardWriter,
  })  : _urlLauncher = urlLauncher ?? _defaultLaunchMailto,
        _shareInvoker = shareInvoker ?? _defaultShare,
        _clipboardWriter = clipboardWriter ?? _defaultWriteClipboard;

  static Future<bool> _defaultLaunchMailto(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<void> _defaultShare(ShareParams params) async {
    await SharePlus.instance.share(params);
  }

  static Future<void> _defaultWriteClipboard(String text) {
    return Clipboard.setData(ClipboardData(text: text));
  }

  Future<FeedbackDeliveryResult> submit({
    required FeedbackSubmission submission,
    required AppLocalizations l10n,
    String recipient = supportEmail,
  }) async {
    final mailtoUri = submission.buildMailtoUri(
      l10n: l10n,
      recipient: recipient,
    );

    var emailOpened = false;
    try {
      emailOpened = await _urlLauncher(mailtoUri);
    } catch (_) {
      emailOpened = false;
    }

    if (emailOpened) {
      return FeedbackDeliveryResult.openedEmailClient;
    }

    final emailSubject = submission.buildEmailSubject(l10n);
    final fallbackText = submission.buildShareFallbackText(
      l10n: l10n,
      recipient: recipient,
    );

    try {
      await _shareInvoker(
        ShareParams(
          subject: emailSubject,
          text: fallbackText,
        ),
      );
      return FeedbackDeliveryResult.openedShareFallback;
    } catch (_) {
      await _clipboardWriter('$emailSubject\n\n$fallbackText');
      return FeedbackDeliveryResult.copiedToClipboard;
    }
  }
}
