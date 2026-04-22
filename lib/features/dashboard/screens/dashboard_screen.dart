import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/providers.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../blocking/screens/app_blocking_screen.dart';
import '../../premium/screens/premium_screen.dart';
import '../../habits/screens/habit_detail_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();

  Future<void> _shareProgress() async {
    try {
      final directory = await getTemporaryDirectory();
      final imagePath = await _screenshotController.captureAndSave(
        directory.path,
        fileName: 'dopamine_score.png',
        pixelRatio: 3.0,
      );
      if (imagePath != null) {
        await Share.shareXFiles(
          [XFile(imagePath)],
          text: 'Check out my Dopamine Score! Detox your brain with Dopamine Reset. 🔥',
        );
      }
    } catch (e) {
      debugPrint('Share error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserModelProvider);
    final habitsAsync = ref.watch(habitsProvider);
    final score = ref.watch(dopamineScoreProvider);
    final weeklyScores = ref.watch(weeklyScoresProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 0,
            pinned: true,
            backgroundColor: AppColors.bg0,
            surfaceTintColor: Colors.transparent,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                userAsync.when(
                  data: (user) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _greeting(),
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      Text(
                        user?.displayName?.split(' ').first ?? 'Friend',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                Row(
                  children: [
                    // Premium badge
                    userAsync.when(
                      data: (user) => user != null && !user.isPremium
                          ? GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const PremiumScreen()),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: AppColors.fireGradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star_rounded,
                                        color: Colors.white, size: 14),
                                    SizedBox(width: 4),
                                    Text(
                                      'Go Pro',
                                      style: TextStyle(
                                        fontFamily: 'Outfit',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AppBlockingScreen()),
                      ),
                      icon: const Icon(Icons.shield_outlined,
                          color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),

                // ── Score Hero Card ──────────────────────────────────────────
                Screenshot(
                  controller: _screenshotController,
                  child: _ScoreHeroCard(score: score, weeklyScores: weeklyScores),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: 0.3),
                const SizedBox(height: 12),
                Center(
                  child: TextButton.icon(
                    onPressed: _shareProgress,
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: const Text('Share Progress'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryLight,
                    ),
                  ),
                ).animate().fadeIn(delay: 600.ms),
                const SizedBox(height: 20),

                // ── Today's Habits ───────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Today's Habits",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See all'),
                    ),
                  ],
                ).animate().fadeIn(delay: 200.ms),

                habitsAsync.when(
                  data: (habits) {
                    if (habits.isEmpty) {
                      return _EmptyHabitsCard()
                          .animate()
                          .fadeIn(delay: 300.ms)
                          .slideY(begin: 0.2);
                    }
                    return Column(
                      children: habits.take(4).map((habit) {
                        return _HabitTile(habit: habit)
                            .animate()
                            .fadeIn(delay: 300.ms)
                            .slideX(begin: 0.2);
                      }).toList(),
                    );
                  },
                  loading: () => const _HabitTileShimmer(),
                  error: (_, __) =>
                      const Text('Failed to load habits',
                          style: TextStyle(color: AppColors.textSecondary)),
                ),
                const SizedBox(height: 20),

                // ── Streak Card ──────────────────────────────────────────────
                userAsync.when(
                  data: (user) => user != null
                      ? _StreakCard(
                              currentStreak: user.currentStreak,
                              longestStreak: user.longestStreak)
                          .animate()
                          .fadeIn(delay: 400.ms)
                          .slideY(begin: 0.2)
                      : const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 20),

                // ── Quick Actions ────────────────────────────────────────────
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleLarge,
                ).animate().fadeIn(delay: 500.ms),
                const SizedBox(height: 12),
                _QuickActions().animate().fadeIn(delay: 550.ms),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

// ── Score Hero Card ──────────────────────────────────────────────────────────

class _ScoreHeroCard extends ConsumerWidget {
  final int score;
  final AsyncValue weeklyScores;

  const _ScoreHeroCard({required this.score, required this.weeklyScores});

  Color get _scoreColor {
    if (score >= 70) return AppColors.success;
    if (score >= 40) return AppColors.warning;
    return AppColors.accent;
  }

  String get _scoreLabel {
    if (score >= 80) return '🔥 Excellent!';
    if (score >= 60) return '✨ Good progress';
    if (score >= 40) return '💪 Keep going';
    return '🎯 Let\'s reset';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surface,
            AppColors.bg2,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(
            color: _scoreColor.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          // Score ring
          ScoreRing(score: score, size: 140),
          const SizedBox(width: 24),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, MMM d').format(DateTime.now()),
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dopamine\nScore',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  _scoreLabel,
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _scoreColor,
                  ),
                ),
                const SizedBox(height: 16),
                // Mini bar chart
                _MiniWeekChart(weeklyScores: weeklyScores),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniWeekChart extends ConsumerWidget {
  final AsyncValue weeklyScores;

  const _MiniWeekChart({required this.weeklyScores});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return weeklyScores.when(
      data: (scores) {
        final data = scores as List;
        if (data.isEmpty) {
          return const SizedBox(height: 32);
        }
        return SizedBox(
          height: 32,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final score = i < data.length
                  ? (data[data.length - 1 - i]).score as int
                  : 0;
              final height = (score / 100 * 32).clamp(4.0, 32.0);
              Color color = AppColors.textDisabled;
              if (score >= 70) color = AppColors.success;
              else if (score >= 40) color = AppColors.warning;
              else if (score > 0) color = AppColors.accent;

              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: height,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
        );
      },
      loading: () => const SizedBox(height: 32),
      error: (_, __) => const SizedBox(height: 32),
    );
  }
}

// ── Habit Tile ───────────────────────────────────────────────────────────────

class _HabitTile extends ConsumerWidget {
  final dynamic habit;

  const _HabitTile({required this.habit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = habit.isCompletedToday();

    return GestureDetector(
      onTap: () async {
        await ref
            .read(firestoreServiceProvider)
            .toggleHabitCompletion(habit);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCompleted
              ? AppColors.success.withValues(alpha: 0.1)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted
                ? AppColors.success.withValues(alpha: 0.5)
                : AppColors.glassBorder,
          ),
        ),
        child: Row(
          children: [
            // Category emoji
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.success.withValues(alpha: 0.2)
                    : AppColors.bg2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  habit.category.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Name + streak
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isCompleted
                          ? AppColors.success
                          : AppColors.textPrimary,
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  if (habit.streak > 0)
                    Text(
                      '🔥 ${habit.streak} day streak',
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                ],
              ),
            ),

            // Checkbox
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.success : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isCompleted
                      ? AppColors.success
                      : AppColors.textTertiary,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check_rounded,
                      color: Colors.white, size: 18)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHabitsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          const Text('✨', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text(
            'No habits yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Add your first habit to start building streaks',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _HabitTileShimmer extends StatelessWidget {
  const _HabitTileShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (i) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          height: 70,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
        ).animate(onPlay: (c) => c.repeat()).shimmer(
              duration: 1200.ms,
              color: AppColors.surfaceLight,
            ),
      ),
    );
  }
}

// ── Streak Card ──────────────────────────────────────────────────────────────

class _StreakCard extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;

  const _StreakCard({
    required this.currentStreak,
    required this.longestStreak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.warning.withValues(alpha: 0.15),
            AppColors.accent.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          StreakBadge(streak: currentStreak, size: 60),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Streak',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                Text(
                  '$currentStreak days',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.warning,
                  ),
                ),
                Text(
                  'Best: $longestStreak days',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: AppColors.warning, size: 32),
              Text(
                currentStreak > 0 ? 'On fire!' : 'Start now',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Quick Actions ────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: [
        _QuickActionCard(
          emoji: '📵',
          label: 'Block Apps',
          color: AppColors.accent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AppBlockingScreen()),
          ),
        ),
        _QuickActionCard(
          emoji: '⭐',
          label: 'Go Premium',
          color: AppColors.warning,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PremiumScreen()),
          ),
        ),
        _QuickActionCard(
          emoji: '📊',
          label: 'Weekly Stats',
          color: AppColors.secondary,
          onTap: () {},
        ),
        _QuickActionCard(
          emoji: '🔔',
          label: 'Reminders',
          color: AppColors.primary,
          onTap: () {},
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
