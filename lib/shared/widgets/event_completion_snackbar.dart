import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../features/academic_events/domain/academic_event_model.dart';
import '../../l10n/l10n.dart';

/// Alterna el estado completado de una actividad académica mostrando un
/// [SnackBar] con opción «Deshacer» que se oculta automáticamente.
///
/// Captura el [ScaffoldMessengerState], el notificador y el identificador de la
/// actividad antes de mutar el estado para evitar errores `StateError` cuando
/// la tarjeta se desmonta de la lista y garantiza `persist: false` (en Material 3
/// un [SnackBar] con `action` persiste indefinidamente salvo que se indique `false`).
Future<void> toggleEventCompletionWithUndo({
  required BuildContext context,
  required WidgetRef ref,
  required AcademicEventModel event,
}) async {
  HapticFeedback.lightImpact();
  final String eventId = event.id;
  final String subjectId = event.subjectId;
  final String eventTitle = event.title;
  final bool previousCompleted = event.isCompleted;
  final DateTime? previousCompletedAt = event.completedAt;
  final bool nextCompleted = !previousCompleted;
  final bool wasActiveInPomodoro =
      nextCompleted && ref.read(pomodoroProvider).activeEventId == eventId;
  final bool wasActiveInUnbounded = nextCompleted &&
      ref.read(unboundedSessionProvider).activeEventId == eventId;
  final notifier = ref.read(academicEventsProvider.notifier);
  final pomoNotifier = ref.read(pomodoroProvider.notifier);
  final unboundedNotifier = ref.read(unboundedSessionProvider.notifier);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;

  await notifier.setCompleted(eventId, nextCompleted);

  if (messenger == null || !messenger.mounted) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 4),
        dismissDirection: DismissDirection.horizontal,
        content: Text(
          previousCompleted
              ? l10n.eventUndoReopened(eventTitle)
              : l10n.eventUndoCompleted(eventTitle),
        ),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () {
            unawaited(() async {
              await notifier.setCompleted(
                eventId,
                previousCompleted,
                completedAtOverride: previousCompletedAt,
                useOverrideWhenNull: true,
              );
              if (wasActiveInPomodoro) {
                await pomoNotifier.selectSubjectAndEvent(subjectId, eventId);
              }
              if (wasActiveInUnbounded) {
                await unboundedNotifier.selectSubjectAndEvent(
                  subjectId,
                  eventId,
                );
              }
            }());
          },
        ),
      ),
    );
}
