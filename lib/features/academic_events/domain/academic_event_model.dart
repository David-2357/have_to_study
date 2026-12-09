import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';

enum EventType {
  exam,
  assignment,
  academicActivity;

  String get displayName {
    switch (this) {
      case EventType.exam:
        return 'Examen';
      case EventType.assignment:
        return 'Entrega Proyecto';
      case EventType.academicActivity:
        return 'Deberes';
    }
  }

  String localizedDisplayName(AppLocalizations l10n) {
    switch (this) {
      case EventType.exam:
        return l10n.eventTypeExam;
      case EventType.assignment:
        return l10n.eventTypeAssignment;
      case EventType.academicActivity:
        return l10n.eventTypeActivity;
    }
  }

  String get shortTag {
    switch (this) {
      case EventType.exam:
        return 'EXAMEN';
      case EventType.assignment:
        return 'ENTREGA PROYECTO';
      case EventType.academicActivity:
        return 'DEBERES';
    }
  }

  String localizedShortTag(AppLocalizations l10n) {
    switch (this) {
      case EventType.exam:
        return l10n.eventTypeExamUpper;
      case EventType.assignment:
        return l10n.eventTypeAssignmentUpper;
      case EventType.academicActivity:
        return l10n.eventTypeActivityUpper;
    }
  }

  Color get color {
    switch (this) {
      case EventType.exam:
        return AppColors.exam;
      case EventType.assignment:
        return AppColors.assignment;
      case EventType.academicActivity:
        return AppColors.activity;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case EventType.exam:
        return AppColors.examLight;
      case EventType.assignment:
        return AppColors.assignmentLight;
      case EventType.academicActivity:
        return AppColors.activityLight;
    }
  }

  Color displayBackgroundColor(bool isDark) {
    if (isDark) {
      return color.withValues(alpha: 0.22);
    }
    return backgroundColor;
  }

  Color displayForegroundColor(bool isDark) {
    if (isDark) {
      switch (this) {
        case EventType.exam:
          return const Color(0xFFFCA5A5);
        case EventType.assignment:
          return AppColors.purpleOnDark;
        case EventType.academicActivity:
          return const Color(0xFF93C5FD);
      }
    }
    return color;
  }

  IconData get iconData {
    switch (this) {
      case EventType.exam:
        return Icons.edit_calendar_rounded;
      case EventType.assignment:
        return Icons.folder_zip_rounded;
      case EventType.academicActivity:
        return Icons.assignment_turned_in_rounded;
    }
  }

  bool get defaultHasGoal => this == EventType.exam;

  bool get defaultIsPriority => this != EventType.academicActivity;
}

class AcademicEventModel {
  final String id;
  final String subjectId;
  final String title;
  final EventType type;
  final String description;
  final DateTime dueAt;
  final bool hasDueTime;
  final bool hasGoal;
  final int targetMinutes;
  final int completedPomodoros;
  final bool isCompleted;
  final DateTime? completedAt;
  final int academicWeight; // Ponderación opcional en nota (ej. 30%)
  final bool isPriority;

  AcademicEventModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.type,
    this.description = '',
    required this.dueAt,
    this.hasDueTime = false,
    bool? hasGoal,
    int? targetMinutes,
    int? targetPomodoros,
    this.completedPomodoros = 0,
    this.isCompleted = false,
    this.completedAt,
    this.academicWeight = 0,
    bool? isPriority,
  })  : hasGoal = hasGoal ?? type.defaultHasGoal,
        isPriority = isPriority ?? type.defaultIsPriority,
        targetMinutes = targetMinutes ??
            (targetPomodoros != null ? targetPomodoros * 25 : 100);

  int get targetPomodoros => targetMinutes > 0 ? (targetMinutes / 25).ceil() : 1;

  double get progress {
    if (targetMinutes <= 0) return isCompleted ? 1.0 : 0.0;
    final targetSecs = targetMinutes * 60;
    final completedSecs = completedPomodoros * 25 * 60;
    final val = completedSecs / targetSecs;
    return val.clamp(0.0, 1.0);
  }

  int get progressPercent => (progress * 100).round();

  AcademicEventModel copyWith({
    String? id,
    String? subjectId,
    String? title,
    EventType? type,
    String? description,
    DateTime? dueAt,
    bool? hasDueTime,
    bool? hasGoal,
    int? targetMinutes,
    int? targetPomodoros,
    int? completedPomodoros,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    int? academicWeight,
    bool? isPriority,
  }) {
    return AcademicEventModel(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      type: type ?? this.type,
      description: description ?? this.description,
      dueAt: dueAt ?? this.dueAt,
      hasDueTime: hasDueTime ?? this.hasDueTime,
      hasGoal: hasGoal ?? this.hasGoal,
      targetMinutes: targetMinutes ??
          (targetPomodoros != null ? targetPomodoros * 25 : this.targetMinutes),
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
      academicWeight: academicWeight ?? this.academicWeight,
      isPriority: isPriority ?? this.isPriority,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'title': title,
    'type': type.name,
    'description': description,
    'dueAt': dueAt.toIso8601String(),
    'hasDueTime': hasDueTime,
    'hasGoal': hasGoal,
    'targetMinutes': targetMinutes,
    'targetPomodoros': targetPomodoros,
    'completedPomodoros': completedPomodoros,
    'isCompleted': isCompleted,
    'completedAt': completedAt?.toIso8601String(),
    'academicWeight': academicWeight,
    'isPriority': isPriority,
  };

  factory AcademicEventModel.fromJson(Map<String, dynamic> json) {
    final type = EventType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => EventType.exam,
    );
    return AcademicEventModel(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String,
      title: json['title'] as String,
      type: type,
      description: json['description'] as String? ?? '',
      dueAt: DateTime.parse(json['dueAt'] as String),
      hasDueTime: json['hasDueTime'] as bool? ?? true,
      hasGoal: json['hasGoal'] as bool? ?? true,
      targetMinutes: json['targetMinutes'] as int?,
      targetPomodoros: json['targetPomodoros'] as int?,
      completedPomodoros: json['completedPomodoros'] as int? ?? 0,
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedAt: json['completedAt'] is String
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      academicWeight: json['academicWeight'] as int? ?? 0,
      isPriority: json['isPriority'] as bool? ?? false,
    );
  }
}
