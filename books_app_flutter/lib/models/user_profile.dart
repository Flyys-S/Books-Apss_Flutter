class UserProfile {
  final String id;
  final String displayName;
  final String email;
  final String? avatarUrl;
  final int dailyReadingGoalMin;
  final int currentStreak;
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    this.avatarUrl,
    this.dailyReadingGoalMin = 20,
    this.currentStreak = 0,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String? ?? '',
      displayName: json['display_name'] as String? ?? 'Reader',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      dailyReadingGoalMin: (json['daily_reading_goal_min'] as num?)?.toInt() ?? 20,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'email': email,
      'avatar_url': avatarUrl,
      'daily_reading_goal_min': dailyReadingGoalMin,
      'current_streak': currentStreak,
      'created_at': createdAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? displayName,
    String? email,
    String? avatarUrl,
    int? dailyReadingGoalMin,
    int? currentStreak,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      dailyReadingGoalMin: dailyReadingGoalMin ?? this.dailyReadingGoalMin,
      currentStreak: currentStreak ?? this.currentStreak,
      createdAt: createdAt,
    );
  }
}

