import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';

import 'package:have_to_study/core/errors/app_error_models.dart';
import 'package:have_to_study/core/services/feedback_service.dart';
import 'package:have_to_study/core/theme/app_theme.dart';
import 'package:have_to_study/features/feedback/domain/feedback_models.dart';
import 'package:have_to_study/features/feedback/presentation/feedback_screen.dart';
import 'package:have_to_study/l10n/generated/app_localizations.dart';
import 'package:have_to_study/l10n/generated/app_localizations_en.dart';
import 'package:have_to_study/shared/widgets/app_error_modal.dart';

void main() {
  final l10nEn = AppLocalizationsEn();

  const sampleMetadata = FeedbackTechnicalMetadata(
    appVersion: '1.2.1+4',
    platform: 'Android',
    osVersion: 'Android 16 (API 36)',
  );

  group('FeedbackSubmission & FeedbackTechnicalMetadata', () {
    test('builds RFC-6068 mailto URI without + spaces and includes required metadata', () {
      const submission = FeedbackSubmission(
        type: FeedbackType.suggestion,
        subject: 'Add subject color filter',
        description: 'It would be helpful to filter calendar items by color.',
        metadata: sampleMetadata,
      );

      final uri = submission.buildMailtoUri(l10n: l10nEn);
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'david2357.support@gmail.com');
      expect(uri.query, isNot(contains('+')));
      expect(uri.query, contains('%20'));

      final params = Uri.splitQueryString(uri.query);
      expect(
        params['subject'],
        '[Have to Study · Suggestion] Add subject color filter',
      );
      final body = params['body']!;
      expect(body, contains('Type: Suggestion'));
      expect(body, contains('Subject: Add subject color filter'));
      expect(body, isNot(contains('Follow-up email:')));
      expect(
        body,
        contains('It would be helpful to filter calendar items by color.'),
      );
      expect(body, contains('App version: 1.2.1+4'));
      expect(body, contains('Platform: Android'));
      expect(body, contains('OS version: Android 16 (API 36)'));
    });

    test('validates optional email and sanitizes OS version strings', () {
      expect(FeedbackSubmission.isValidOptionalEmail(null), isTrue);
      expect(FeedbackSubmission.isValidOptionalEmail(''), isTrue);
      expect(FeedbackSubmission.isValidOptionalEmail('   '), isTrue);
      expect(
        FeedbackSubmission.isValidOptionalEmail('student@university.edu'),
        isTrue,
      );
      expect(FeedbackSubmission.isValidOptionalEmail('not-an-email'), isFalse);
      expect(FeedbackSubmission.isValidOptionalEmail('missing@tld'), isFalse);

      final sanitized = FeedbackTechnicalMetadata.sanitizeOsVersion(
        '"Darwin Kernel Version 23.4.0"; root:xnu-10063/Users/alex/build',
      );
      expect(sanitized, 'Darwin Kernel Version 23.4.0');
      expect(sanitized, isNot(contains('/Users/alex')));
    });
  });

  group('FeedbackService delivery & fallbacks', () {
    const submission = FeedbackSubmission(
      type: FeedbackType.bug,
      subject: 'Timer notification issue',
      description: 'Paused state took a moment to refresh.',
      replyEmail: 'tester@example.com',
      metadata: sampleMetadata,
    );

    test('opens email client via mailto when supported', () async {
      Uri? launchedUri;
      var shareCalled = false;

      final service = FeedbackService(
        urlLauncher: (uri) async {
          launchedUri = uri;
          return true;
        },
        shareInvoker: (_) async {
          shareCalled = true;
        },
      );

      final result = await service.submit(
        submission: submission,
        l10n: l10nEn,
      );

      expect(result, FeedbackDeliveryResult.openedEmailClient);
      expect(launchedUri, isNotNull);
      expect(launchedUri!.scheme, 'mailto');
      expect(launchedUri!.path, FeedbackService.supportEmail);
      expect(
        Uri.splitQueryString(launchedUri!.query)['body'],
        contains('Follow-up email: tester@example.com'),
      );
      expect(shareCalled, isFalse);
    });

    test('falls back to share_plus with recipient email when mailto fails', () async {
      ShareParams? capturedShare;

      final service = FeedbackService(
        urlLauncher: (_) async => false,
        shareInvoker: (params) async {
          capturedShare = params;
        },
      );

      final result = await service.submit(
        submission: submission,
        l10n: l10nEn,
      );

      expect(result, FeedbackDeliveryResult.openedShareFallback);
      expect(capturedShare, isNotNull);
      expect(
        capturedShare!.subject,
        '[Have to Study · Bug Report] Timer notification issue',
      );
      expect(capturedShare!.text, contains(FeedbackService.supportEmail));
      expect(capturedShare!.text, contains('App version: 1.2.1+4'));
    });

    test('falls back to clipboard if both mailto and share_plus fail', () async {
      String? copiedText;

      final service = FeedbackService(
        urlLauncher: (_) async => throw Exception('no mail client'),
        shareInvoker: (_) async => throw Exception('share unavailable'),
        clipboardWriter: (text) async {
          copiedText = text;
        },
      );

      final result = await service.submit(
        submission: submission,
        l10n: l10nEn,
      );

      expect(result, FeedbackDeliveryResult.copiedToClipboard);
      expect(copiedText, isNotNull);
      expect(copiedText, contains(FeedbackService.supportEmail));
      expect(copiedText, contains('Paused state took a moment to refresh.'));
    });
  });

  group('AppErrorModal -> FeedbackScreen integration', () {
    testWidgets(
      'Send error button opens FeedbackScreen with Bug category and pre-filled HTS-* report',
      (tester) async {
        final report = AppErrorReport(
          errorCode: AppErrorCode.bkp202,
          origin: AppErrorOrigin.settings,
          signature: '4B9E',
          exceptionType: 'AppFormatException',
          location: 'backup_service.dart:170',
          route: '/settings',
          occurredAt: DateTime(2026, 12, 16, 10, 30),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => AppErrorModal.show(context, report),
                    child: const Text('Open Error'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Error'));
        await tester.pumpAndSettle();

        expect(find.text(report.fullCode), findsOneWidget);
        expect(find.text('Send error'), findsOneWidget);

        await tester.tap(find.text('Send error'));
        await tester.pumpAndSettle();

        expect(find.byType(FeedbackScreen), findsOneWidget);
        expect(find.text('Error report attached'), findsOneWidget);

        final subjectField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('feedback_subject_field')),
        );
        final descriptionField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('feedback_description_field')),
        );

        expect(subjectField.controller!.text, contains(report.fullCode));
        expect(descriptionField.controller!.text, contains(report.fullCode));
        expect(
          descriptionField.controller!.text,
          contains('backup_service.dart:170'),
        );
      },
    );

    testWidgets(
      'FeedbackScreen validates required fields and submits without requiring email',
      (tester) async {
        Uri? submittedUri;
        final fakeService = FeedbackService(
          urlLauncher: (uri) async {
            submittedUri = uri;
            return true;
          },
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: FeedbackScreen(
              feedbackService: fakeService,
              technicalMetadata: sampleMetadata,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final submitFinder = find.byKey(
          const ValueKey('feedback_submit_button'),
        );
        await tester.ensureVisible(submitFinder);
        await tester.tap(submitFinder);
        await tester.pumpAndSettle();

        expect(find.text('Please enter a subject.'), findsOneWidget);
        expect(find.text('Please enter a description.'), findsOneWidget);
        expect(submittedUri, isNull);

        await tester.enterText(
          find.byKey(const ValueKey('feedback_subject_field')),
          'Suggestion for calendar',
        );
        await tester.enterText(
          find.byKey(const ValueKey('feedback_description_field')),
          'Allow jumping back to today from any month.',
        );
        await tester.enterText(
          find.byKey(const ValueKey('feedback_email_field')),
          'invalid-email',
        );

        await tester.ensureVisible(submitFinder);
        await tester.tap(submitFinder);
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Enter a valid email address or leave this field blank.',
          ),
          findsOneWidget,
        );
        expect(submittedUri, isNull);

        // Clear optional email and submit successfully
        await tester.enterText(
          find.byKey(const ValueKey('feedback_email_field')),
          '',
        );
        await tester.ensureVisible(submitFinder);
        await tester.tap(submitFinder);
        await tester.pumpAndSettle();

        expect(submittedUri, isNotNull);
        expect(submittedUri!.scheme, 'mailto');
        expect(submittedUri!.path, 'david2357.support@gmail.com');
      },
    );
  });
}
