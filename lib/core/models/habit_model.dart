import 'package:cloud_firestore/cloud_firestore.dart';

enum HabitCategory {
  health,
  study,
  digitalDetox,
  mindfulness,
  fitness,
  social,
  finance,
  custom,
}

extension HabitCategoryExtension on HabitCategory {
  String get displayName {
    switch (this) {
      case HabitCategory.health:
        return 'Health';
      case HabitCategory.study:
        return 'Study';
      case HabitCategory.digitalDetox:
        return 'Digital Detox';
      case HabitCategory.mindfulness:
        return 'Mindfulness';
      case HabitCategory.fitness:
        return 'Fitness';
      case HabitCategory.social:
        return 'Social';
      case HabitCategory.finance:
        return 'Finance';
      case HabitCategory.custom:
        return 'Custom';
    }
  }

  String get emoji {
    switch (this) {
      case HabitCategory.health:
        return '🌿';
      case HabitCategory.study:
        return '📚';
      case HabitCategory.digitalDetox:
        return '📵';
      case HabitCategory.mindfulness:
        return '🧘';
      case HabitCategory.fitness:
        return '💪';
      case HabitCategory.social:
        return '👥';
      case HabitCategory.finance:
        return '💰';
      case HabitCategory.custom:
        return '⭐';
    }
  }

  static HabitCategory fromString(String value) {
    return HabitCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => HabitCategory.custom,
    );
  }
}

class HabitModel {
  final String id;
  final String userId;
  final String name;
  final String description;
  final HabitCategory category;
  final int streak;
  final int longestStreak;
  final List<String> completedDates; // "yyyy-MM-dd"
  final DateTime createdAt;
  final bool isActive;
  final int pointsPerCompletion;
  final String? reminderTime; // "HH:mm"

  const HabitModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description = '',
    required this.category,
    this.streak = 0,
    this.longestStreak = 0,
    this.completedDates = const [],
    required this.createdAt,
    this.isActive = true,
    this.pointsPerCompletion = 5,
    this.reminderTime,
  });

  bool isCompletedToday() {
    final today = _dateKey(DateTime.now());
    return completedDates.contains(today);
  }

  bool wasCompletedOn(DateTime date) {
    return completedDates.contains(_dateKey(date));
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  double get completionRate {
    if (completedDates.isEmpty) return 0.0;
    final daysSinceCreation = DateTime.now().difference(createdAt).inDays + 1;
    return completedDates.length / daysSinceCreation;
  }

  factory HabitModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HabitModel(
      id: doc.id,
      userId: data['user_id'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: HabitCategoryExtension.fromString(data['category'] ?? 'custom'),
      streak: data['streak'] ?? 0,
      longestStreak: data['longest_streak'] ?? 0,
      completedDates: List<String>.from(data['completed_dates'] ?? []),
      createdAt: data['created_at'] != null
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.now(),
      isActive: data['is_active'] ?? true,
      pointsPerCompletion: data['points_per_completion'] ?? 5,
      reminderTime: data['reminder_time'],
    );
  }

  Map<String, dynamic> toFirestore() => {
        'user_id': userId,
        'name': name,
        'description': description,
        'category': category.name,
        'streak': streak,
        'longest_streak': longestStreak,
        'completed_dates': completedDates,
        'created_at': Timestamp.fromDate(createdAt),
        'is_active': isActive,
        'points_per_completion': pointsPerCompletion,
        'reminder_time': reminderTime,
      };

  HabitModel copyWith({
    String? name,
    String? description,
    HabitCategory? category,
    int? streak,
    int? longestStreak,
    List<String>? completedDates,
    bool? isActive,
    int? pointsPerCompletion,
    String? reminderTime,
  }) {
    return HabitModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      streak: streak ?? this.streak,
      longestStreak: longestStreak ?? this.longestStreak,
      completedDates: completedDates ?? this.completedDates,
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
      pointsPerCompletion: pointsPerCompletion ?? this.pointsPerCompletion,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }
}
