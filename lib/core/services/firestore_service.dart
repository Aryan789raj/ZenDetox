import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/habit_model.dart';
import '../models/session_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Users ────────────────────────────────────────────────────────────────

  Stream<UserModel?> watchUser(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<void> updateUserGoals(String userId, List<String> goals) async {
    await _db.collection('users').doc(userId).update({'goals': goals});
  }

  Future<void> updateUserStreak(
      String userId, int currentStreak, int longestStreak) async {
    await _db.collection('users').doc(userId).update({
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
    });
  }

  // ─── Habits ───────────────────────────────────────────────────────────────

  Stream<List<HabitModel>> watchHabits(String userId) {
    return _db
        .collection('habits')
        .where('user_id', isEqualTo: userId)
        .where('is_active', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map(HabitModel.fromFirestore).toList());
  }

  Future<HabitModel> createHabit(HabitModel habit) async {
    final ref = await _db.collection('habits').add(habit.toFirestore());
    return habit.copyWith();
  }

  Future<void> updateHabit(HabitModel habit) async {
    await _db
        .collection('habits')
        .doc(habit.id)
        .update(habit.toFirestore());
  }

  Future<void> deleteHabit(String habitId) async {
    await _db.collection('habits').doc(habitId).update({'is_active': false});
  }

  Future<void> toggleHabitCompletion(HabitModel habit) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final isCompleted = habit.completedDates.contains(today);

    List<String> newDates = List.from(habit.completedDates);
    int newStreak = habit.streak;
    int newLongest = habit.longestStreak;

    if (isCompleted) {
      newDates.remove(today);
      newStreak = _calculateStreak(newDates) ;
    } else {
      newDates.add(today);
      newStreak = _calculateStreak(newDates);
      if (newStreak > newLongest) newLongest = newStreak;
    }

    await _db.collection('habits').doc(habit.id).update({
      'completed_dates': newDates,
      'streak': newStreak,
      'longest_streak': newLongest,
    });
  }

  int _calculateStreak(List<String> dates) {
    if (dates.isEmpty) return 0;
    final sorted = List<String>.from(dates)..sort((a, b) => b.compareTo(a));
    int streak = 0;
    DateTime check = DateTime.now();

    for (final dateStr in sorted) {
      final date = DateFormat('yyyy-MM-dd').parse(dateStr);
      final diff = check.difference(date).inDays;
      if (diff <= 1) {
        streak++;
        check = date;
      } else {
        break;
      }
    }
    return streak;
  }

  // ─── Focus Sessions ───────────────────────────────────────────────────────

  Future<String> startFocusSession(FocusSession session) async {
    final ref = await _db.collection('sessions').add(session.toFirestore());
    return ref.id;
  }

  Future<void> completeFocusSession(
      String sessionId, int completedMinutes, int pointsEarned) async {
    await _db.collection('sessions').doc(sessionId).update({
      'completed_minutes': completedMinutes,
      'completed': true,
      'points_earned': pointsEarned,
      'ended_at': Timestamp.now(),
    });
  }

  Future<void> failFocusSession(String sessionId, int completedMinutes) async {
    await _db.collection('sessions').doc(sessionId).update({
      'completed_minutes': completedMinutes,
      'completed': false,
      'ended_at': Timestamp.now(),
    });
  }

  Stream<List<FocusSession>> watchRecentSessions(String userId, {int limit = 20}) {
    return _db
        .collection('sessions')
        .where('user_id', isEqualTo: userId)
        .orderBy('started_at', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(FocusSession.fromFirestore).toList());
  }

  // ─── Blocked Apps ─────────────────────────────────────────────────────────

  Stream<List<BlockedApp>> watchBlockedApps(String userId) {
    return _db
        .collection('blocked_apps')
        .where('user_id', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs.map(BlockedApp.fromFirestore).toList());
  }

  Future<void> addBlockedApp(BlockedApp app) async {
    await _db.collection('blocked_apps').add(app.toFirestore());
  }

  Future<void> removeBlockedApp(String appId) async {
    await _db.collection('blocked_apps').doc(appId).delete();
  }

  Future<void> incrementBlockedCount(String appId) async {
    await _db.collection('blocked_apps').doc(appId).update({
      'blocked_count': FieldValue.increment(1),
    });
  }

  // ─── Daily Scores ─────────────────────────────────────────────────────────

  Future<void> saveDailyScore(DailyScore score) async {
    final docId = '${score.userId}_${score.date}';
    await _db.collection('daily_scores').doc(docId).set(
          score.toFirestore(),
          SetOptions(merge: true),
        );
  }

  Stream<List<DailyScore>> watchWeeklyScores(String userId) {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    final dateStr = DateFormat('yyyy-MM-dd').format(sevenDaysAgo);
    return _db
        .collection('daily_scores')
        .where('user_id', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: dateStr)
        .orderBy('date')
        .snapshots()
        .map((snap) => snap.docs.map(DailyScore.fromFirestore).toList());
  }

  Future<DailyScore?> getTodayScore(String userId) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final docId = '${userId}_$today';
    final doc = await _db.collection('daily_scores').doc(docId).get();
    if (!doc.exists) return null;
    return DailyScore.fromFirestore(doc);
  }
}
