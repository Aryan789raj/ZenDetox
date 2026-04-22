import 'package:cloud_firestore/cloud_firestore.dart';

class FocusSession {
  final String id;
  final String userId;
  final int durationMinutes;
  final int completedMinutes;
  final bool completed;
  final bool strictMode;
  final int pointsEarned;
  final DateTime startedAt;
  final DateTime? endedAt;

  const FocusSession({
    required this.id,
    required this.userId,
    required this.durationMinutes,
    this.completedMinutes = 0,
    this.completed = false,
    this.strictMode = false,
    this.pointsEarned = 0,
    required this.startedAt,
    this.endedAt,
  });

  double get progressPercent =>
      durationMinutes > 0 ? completedMinutes / durationMinutes : 0;

  factory FocusSession.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FocusSession(
      id: doc.id,
      userId: data['user_id'] ?? '',
      durationMinutes: data['duration_minutes'] ?? 25,
      completedMinutes: data['completed_minutes'] ?? 0,
      completed: data['completed'] ?? false,
      strictMode: data['strict_mode'] ?? false,
      pointsEarned: data['points_earned'] ?? 0,
      startedAt: data['started_at'] != null
          ? (data['started_at'] as Timestamp).toDate()
          : DateTime.now(),
      endedAt: data['ended_at'] != null
          ? (data['ended_at'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'user_id': userId,
        'duration_minutes': durationMinutes,
        'completed_minutes': completedMinutes,
        'completed': completed,
        'strict_mode': strictMode,
        'points_earned': pointsEarned,
        'started_at': Timestamp.fromDate(startedAt),
        'ended_at': endedAt != null ? Timestamp.fromDate(endedAt!) : null,
      };
}

class BlockedApp {
  final String id;
  final String userId;
  final String packageName;
  final String appName;
  final bool isActive;
  final int blockedCount;
  final DateTime addedAt;

  const BlockedApp({
    required this.id,
    required this.userId,
    required this.packageName,
    required this.appName,
    this.isActive = true,
    this.blockedCount = 0,
    required this.addedAt,
  });

  factory BlockedApp.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BlockedApp(
      id: doc.id,
      userId: data['user_id'] ?? '',
      packageName: data['package_name'] ?? '',
      appName: data['app_name'] ?? '',
      isActive: data['is_active'] ?? true,
      blockedCount: data['blocked_count'] ?? 0,
      addedAt: data['added_at'] != null
          ? (data['added_at'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'user_id': userId,
        'package_name': packageName,
        'app_name': appName,
        'is_active': isActive,
        'blocked_count': blockedCount,
        'added_at': Timestamp.fromDate(addedAt),
      };
}

class DailyScore {
  final String id;
  final String userId;
  final String date; // "yyyy-MM-dd"
  final int score;
  final int habitsCompleted;
  final int habitsTotal;
  final int focusMinutes;
  final int blockedAttempts;

  const DailyScore({
    required this.id,
    required this.userId,
    required this.date,
    required this.score,
    this.habitsCompleted = 0,
    this.habitsTotal = 0,
    this.focusMinutes = 0,
    this.blockedAttempts = 0,
  });

  factory DailyScore.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DailyScore(
      id: doc.id,
      userId: data['user_id'] ?? '',
      date: data['date'] ?? '',
      score: data['score'] ?? 0,
      habitsCompleted: data['habits_completed'] ?? 0,
      habitsTotal: data['habits_total'] ?? 0,
      focusMinutes: data['focus_minutes'] ?? 0,
      blockedAttempts: data['blocked_attempts'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'user_id': userId,
        'date': date,
        'score': score,
        'habits_completed': habitsCompleted,
        'habits_total': habitsTotal,
        'focus_minutes': focusMinutes,
        'blocked_attempts': blockedAttempts,
      };
}
