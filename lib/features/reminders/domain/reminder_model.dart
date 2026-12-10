class ReminderModel {
  final String id;
  final String title;
  final String? subjectId;
  final DateTime date;

  ReminderModel({
    required this.id,
    required this.title,
    this.subjectId,
    required DateTime date,
  }) : date = normalizeDate(date);

  static DateTime normalizeDate(DateTime value) {
    final local = value.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  ReminderModel copyWith({
    String? id,
    String? title,
    String? subjectId,
    bool clearSubject = false,
    DateTime? date,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subjectId: clearSubject ? null : (subjectId ?? this.subjectId),
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subjectId': subjectId,
        'date': date.toIso8601String(),
      };

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      id: json['id'] as String,
      title: json['title'] as String,
      subjectId: json['subjectId'] as String?,
      date: DateTime.parse(json['date'] as String),
    );
  }
}
