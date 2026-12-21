import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../domain/reminder_model.dart';

/// Deletes [reminder] and displays a transient [SnackBar] with an Undo action
/// that restores the reminder and reschedules its notification.
Future<void> deleteReminderWithUndo({
  required BuildContext context,
  required WidgetRef ref,
  required ReminderModel reminder,
  VoidCallback? onDeletedBeforeToast,
}) async {
  HapticFeedback.lightImpact();
  final notifier = ref.read(remindersProvider.notifier);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;

  await notifier.deleteReminder(reminder.id);
  onDeletedBeforeToast?.call();

  if (messenger == null || !messenger.mounted) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 4),
        dismissDirection: DismissDirection.horizontal,
        content: Text(l10n.reminderUndoDeleted(reminder.title)),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () {
            unawaited(notifier.restoreReminder(reminder));
          },
        ),
      ),
    );
}
