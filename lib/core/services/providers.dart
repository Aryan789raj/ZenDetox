import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';
import '../models/habit_model.dart';
import '../models/session_model.dart';

// ─── Services ─────────────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final firestoreServiceProvider =
    Provider<FirestoreService>((ref) => FirestoreService());

// ─── Auth State ───────────────────────────────────────────────────────────

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final currentUserModelProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.watch(firestoreServiceProvider).watchUser(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

// ─── Habits ───────────────────────────────────────────────────────────────

final habitsProvider = StreamProvider<List<HabitModel>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).watchHabits(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

final todayHabitsProvider = Provider<AsyncValue<List<HabitModel>>>((ref) {
  final habits = ref.watch(habitsProvider);
  return habits;
});

// ─── Focus Sessions ───────────────────────────────────────────────────────

final recentSessionsProvider = StreamProvider<List<FocusSession>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).watchRecentSessions(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Blocked Apps ─────────────────────────────────────────────────────────

final blockedAppsProvider = StreamProvider<List<BlockedApp>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).watchBlockedApps(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Daily Scores ─────────────────────────────────────────────────────────

final weeklyScoresProvider = StreamProvider<List<DailyScore>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).watchWeeklyScores(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ─── Dopamine Score ───────────────────────────────────────────────────────

final dopamineScoreProvider = Provider<int>((ref) {
  final habits = ref.watch(habitsProvider);
  final sessions = ref.watch(recentSessionsProvider);
  final blockedApps = ref.watch(blockedAppsProvider);

  int score = 40; // Base score

  habits.whenData((habitList) {
    if (habitList.isEmpty) return;
    final completed = habitList.where((h) => h.isCompletedToday()).length;
    final total = habitList.length;
    final habitScore = (completed / total * 30).round();
    score += habitScore;
  });

  sessions.whenData((sessionList) {
    final today = DateTime.now();
    final todaysSessions = sessionList.where((s) {
      return s.startedAt.year == today.year &&
          s.startedAt.month == today.month &&
          s.startedAt.day == today.day &&
          s.completed;
    });
    final focusMinutes = todaysSessions.fold<int>(
        0, (sum, s) => sum + s.completedMinutes);
    final focusScore = (focusMinutes / 120 * 20).clamp(0, 20).round();
    score += focusScore;
  });

  blockedApps.whenData((apps) {
    final totalBlocked = apps.fold<int>(0, (sum, a) => sum + a.blockedCount);
    final blockScore = (totalBlocked * 2).clamp(0, 10).round();
    score += blockScore;
  });

  return score.clamp(0, 100);
});
