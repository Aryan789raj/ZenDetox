import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/habit_model.dart';
import '../../../shared/widgets/shared_widgets.dart';

class HabitDetailScreen extends StatelessWidget {
  final HabitModel habit;

  const HabitDetailScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final completedCount = habit.completedDates.length;
    final daysSinceCreation =
        DateTime.now().difference(habit.createdAt).inDays + 1;
    final rate = (habit.completionRate * 100).round();

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: Text(habit.category.emoji + ' ' + habit.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Stats grid
            Row(
              children: [
                Expanded(
                    child: _StatCard(
                  label: 'Current Streak',
                  value: '${habit.streak}',
                  unit: 'days',
                  emoji: '🔥',
                  color: AppColors.warning,
                )),
                const SizedBox(width: 12),
                Expanded(
                    child: _StatCard(
                  label: 'Best Streak',
                  value: '${habit.longestStreak}',
                  unit: 'days',
                  emoji: '🏆',
                  color: AppColors.primary,
                )),
              ],
            ).animate().fadeIn().slideY(begin: 0.2),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _StatCard(
                  label: 'Completions',
                  value: '$completedCount',
                  unit: 'total',
                  emoji: '✅',
                  color: AppColors.success,
                )),
                const SizedBox(width: 12),
                Expanded(
                    child: _StatCard(
                  label: 'Success Rate',
                  value: '$rate%',
                  unit: '$daysSinceCreation days',
                  emoji: '📈',
                  color: AppColors.secondary,
                )),
              ],
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
            const SizedBox(height: 24),

            // Completion calendar
            Text(
              'Completion History',
              style: Theme.of(context).textTheme.titleLarge,
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),
            _CompletionCalendar(habit: habit)
                .animate()
                .fadeIn(delay: 300.ms)
                .slideY(begin: 0.2),
            const SizedBox(height: 24),

            // Info card
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.secondary, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'About this habit',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: 'Category',
                    value: habit.category.displayName,
                  ),
                  _InfoRow(
                    label: 'Points/completion',
                    value: '${habit.pointsPerCompletion} pts',
                  ),
                  _InfoRow(
                    label: 'Created',
                    value: DateFormat('MMM d, yyyy').format(habit.createdAt),
                  ),
                  if (habit.description.isNotEmpty)
                    _InfoRow(label: 'Note', value: habit.description),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final String emoji;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.emoji,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            unit,
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 12,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletionCalendar extends StatelessWidget {
  final HabitModel habit;

  const _CompletionCalendar({required this.habit});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(
      35,
      (i) => now.subtract(Duration(days: 34 - i)),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          // Day labels
          Row(
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((d) {
              return Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 11,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: days.length,
            itemBuilder: (_, i) {
              final date = days[i];
              final completed = habit.wasCompletedOn(date);
              final isToday = date.day == now.day &&
                  date.month == now.month &&
                  date.year == now.year;

              return Container(
                decoration: BoxDecoration(
                  color: completed
                      ? AppColors.success
                      : (isToday
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.bg2),
                  borderRadius: BorderRadius.circular(6),
                  border: isToday
                      ? Border.all(color: AppColors.primary, width: 1.5)
                      : null,
                ),
                child: completed
                    ? const Icon(Icons.check,
                        color: Colors.white, size: 14)
                    : null,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 13,
              color: AppColors.textTertiary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
