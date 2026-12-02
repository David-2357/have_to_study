class StudentProfileModel {
  static const String debugUnlockToken = '[DEBUG]';

  final String displayName;
  final String degreeName;
  final String academicPeriod;
  final String? avatarPath;

  StudentProfileModel({
    this.displayName = 'Estudiante',
    this.degreeName = '',
    this.academicPeriod = '',
    this.avatarPath,
  });

  bool get hasDebugUnlockName => displayName.trim() == debugUnlockToken;

  String get initials {
    if (hasDebugUnlockName) return 'DB';
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return 'HS';
  }

  StudentProfileModel copyWith({
    String? displayName,
    String? degreeName,
    String? academicPeriod,
    String? avatarPath,
    bool clearAvatar = false,
  }) {
    return StudentProfileModel(
      displayName: displayName ?? this.displayName,
      degreeName: degreeName ?? this.degreeName,
      academicPeriod: academicPeriod ?? this.academicPeriod,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
    );
  }

  Map<String, dynamic> toJson() => {
    'displayName': displayName,
    'degreeName': degreeName,
    'academicPeriod': academicPeriod,
    'avatarPath': avatarPath,
  };

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) =>
      StudentProfileModel(
        displayName: json['displayName'] as String? ?? 'Estudiante',
        degreeName: json['degreeName'] as String? ?? '',
        academicPeriod: json['academicPeriod'] as String? ?? '',
        avatarPath: json['avatarPath'] as String?,
      );
}
