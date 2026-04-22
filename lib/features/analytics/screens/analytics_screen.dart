import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/session_model.dart';
import '../../../core/services/providers.dart';
import '../../../shared/widgets/shared_widgets.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyScores = ref.watch(weeklyScoresProvider);
    final habitsAsync = ref.watch(habitsProvider);
    final sessionsAsync = ref.watch(recentSessionsProvider);
    final score = ref.watch(dopamineScoreProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(title: const Text('Analytics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Score overview
            _ScoreOverviewCard(score: score)
                .animate()
                .fadeIn()
                .slideY(begin: 0.2),
            const SizedBox(height: 20),

            // Weekly score chart
            Text('7-Day Score Trend',
                    style: Theme.of(context).textTheme.titleLarge)
                .animate()
                .fadeIn(delay: 100.ms),
            const SizedBox(height: 12),
            weeklyScores.when(
              data: (scores) => _WeeklyChart(scores: scores)
                  .animate()
                  .fadeIn(delay: 150.ms)
                  .slideY(begin: 0.2),
              loading: () => const _ChartSkeleton(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),

            // Habit completion rate
            Text('Habit Performance',
                    style: Theme.of(context).textTheme.titleLarge)
                .animate()
                .fadeIn(delay: 200.ms),
            const SizedBox(height: 12),
            habitsAsync.when(
              data: (habits) {
                if (habits.isEmpty) {
                  return const _EmptyCard(
                      message: 'Add habits to see performance stats');
                }
                return _HabitPerformanceList(habits: habits)
                    .animate()
                    .fadeIn(delay: 250.ms)
                    .slideY(begin: 0.2);
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),

            // Focus stats
            Text('Focus Stats', style: Theme.of(context).textTheme.titleLarge)
                .animate()
                .fadeIn(delay: 300.ms),
            const SizedBox(height: 12),
            sessionsAsync.when(
              data: (sessions) =>
                  _FocusStatsCard(sessions: sessions)
                      .animate()
                      .fadeIn(delay: 350.ms)
                      .slideY(begin: 0.2),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

// ── Score Overview ────────────────────────────────────────────────────────────

class _ScoreOverviewCard extends StatelessWidget {
  final int score;

  const _ScoreOverviewCard({required this.score});

  @override
  Widget build(BuildContext context) {
    Color color = AppColors.success;
    String label = 'Excellent!';
    if (score < 40) {
      color = AppColors.accent;
      label = 'Needs work';
    } else if (score < 70) {
      color = AppColors.warning;
      label = 'Good progress';
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          ScoreRing(score: score, size: 120, strokeWidth: 10),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today\'s Score',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                Text(
                  '$score / 100',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Weekly Chart ──────────────────────────────────────────────────────────────

class _WeeklyChart extends StatelessWidget {
  final List<DailyScore> scores;

  const _WeeklyChart({required this.scores});

  @override
  Widget build(BuildContext context) {
    if (scores.isEmpty) {
      return const _EmptyCard(message: 'No data yet — complete habits to see your trend');
    }

    final bars = List.generate(7, (i) {
      final date = DateTime.now().subtract(Duration(days: 6 - i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final score = scores
          .firstWhere((s) => s.date == dateStr,
              orElse: () => DailyScore(
                  id: '', userId: '', date: dateStr, score: 0))
          .score;

      Color color;
      if (score >= 70) color = AppColors.success;
      else if (score >= 40) color = AppColors.warning;
      else color = score > 0 ? AppColors.accent : AppColors.textDisabled;

      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: score.toDouble(),
            color: color,
            width: 28,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: 100,
              color: AppColors.surfaceLight,
            ),
          ),
        ],
      );
    });

    final days = List.generate(
      7,
      (i) => DateFormat('EEE')
          .format(DateTime.now().subtract(Duration(days: 6 - i))),
    );

    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: BarChart(
        BarChartData(
          maxY: 100,
          minY: 0,
          alignment: BarChartAlignment.spaceAround,
          barGroups: bars,
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, _) {
                  return Text(
                    days[val.toInt()],
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}

class _ChartSkeleton extends StatelessWidget {
  const _ChartSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(duration: 1200.ms, color: AppColors.surfaceLight);
  }
}

// ── Habit Performance ─────────────────────────────────────────────────────────

class _HabitPerformanceList extends StatelessWidget {
  final List habits;

  const _HabitPerformanceList({required this.habits});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: habits.map((h) {
        final rate = h.completionRate;
        Color color;
        if (rate >= 0.7) color = AppColors.success;
        else if (rate >= 0.4) color = AppColors.warning;
        else color = AppColors.accent;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text(h.category.emoji,
                      style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      h.name,
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${(rate * 100).round()}%',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: rate,
                  backgroundColor: AppColors.surfaceLight,
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ── Focus Stats ───────────────────────────────────────────────────────────────

class _FocusStatsCard extends StatelessWidget {
  final List<FocusSession> sessions;

  const _FocusStatsCard({required this.sessions});

  @override
  Widget build(BuildContext context) {
    final total = sessions.length;
    final completed = sessions.where((s) => s.completed).length;
    final totalMinutes = sessions
        .where((s) => s.completed)
        .fold<int>(0, (sum, s) => sum + s.durationMinutes);
    final rate = total > 0 ? (completed / total * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          _FocusStat(
            label: 'Sessions',
            value: '$total',
            color: AppColors.primary,
            emoji: '🎯',
          ),
          const _Divider(),
          _FocusStat(
            label: 'Completed',
            value: '$completed',
            color: AppColors.success,
            emoji: '✅',
          ),
          const _Divider(),
          _FocusStat(
            label: 'Minutes',
            value: '$totalMinutes',
            color: AppColors.secondary,
            emoji: '⏱',
          ),
          const _Divider(),
          _FocusStat(
            label: 'Success',
            value: '$rate%',
            color: AppColors.warning,
            emoji: '📈',
          ),
        ],
      ),
    );
  }
}

class _FocusStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String emoji;

  const _FocusStat({
    required this.label,
    required this.value,
    required this.color,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 48,
      color: AppColors.glassBorder,
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String message;

  const _EmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Center(
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
