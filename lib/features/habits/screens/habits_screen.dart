import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/habit_model.dart';
import '../../../core/services/providers.dart';
import '../../../shared/widgets/shared_widgets.dart';
import 'habit_detail_screen.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: const Text('My Habits'),
        actions: [
          IconButton(
            onPressed: () => _showAddHabitSheet(context, ref,
                authState.value?.uid ?? ''),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: habitsAsync.when(
        data: (habits) {
          if (habits.isEmpty) {
            return _EmptyState(
              onAddHabit: () => _showAddHabitSheet(
                  context, ref, authState.value?.uid ?? ''),
            );
          }

          // Group by category
          final grouped = <HabitCategory, List<HabitModel>>{};
          for (final h in habits) {
            grouped.putIfAbsent(h.category, () => []).add(h);
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            itemCount: grouped.entries.length + 1,
            itemBuilder: (ctx, i) {
              if (i == 0) return _HabitStatsBar(habits: habits);

              final entry = grouped.entries.elementAt(i - 1);
              return _CategorySection(
                category: entry.key,
                habits: entry.value,
                ref: ref,
                userId: authState.value?.uid ?? '',
              )
                  .animate()
                  .fadeIn(delay: Duration(milliseconds: i * 80))
                  .slideY(begin: 0.2);
            },
          );
        },
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
            child: Text('Error: $e',
                style: const TextStyle(color: AppColors.textSecondary))),
      ),
    );
  }

  void _showAddHabitSheet(BuildContext context, WidgetRef ref, String userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddHabitSheet(userId: userId, ref: ref),
    );
  }
}

// ── Stats Bar ─────────────────────────────────────────────────────────────────

class _HabitStatsBar extends StatelessWidget {
  final List<HabitModel> habits;

  const _HabitStatsBar({required this.habits});

  @override
  Widget build(BuildContext context) {
    final total = habits.length;
    final completed = habits.where((h) => h.isCompletedToday()).length;
    final rate = total > 0 ? completed / total : 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.15),
            AppColors.secondary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today\'s Progress',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '$completed / $total completed',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: rate,
                    backgroundColor: AppColors.surfaceLight,
                    valueColor: const AlwaysStoppedAnimation(AppColors.success),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                '${(rate * 100).round()}%',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Category Section ──────────────────────────────────────────────────────────

class _CategorySection extends StatelessWidget {
  final HabitCategory category;
  final List<HabitModel> habits;
  final WidgetRef ref;
  final String userId;

  const _CategorySection({
    required this.category,
    required this.habits,
    required this.ref,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Text(category.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                category.displayName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${habits.length}',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...habits.map((habit) => _HabitCard(habit: habit, ref: ref)),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _HabitCard extends StatelessWidget {
  final HabitModel habit;
  final WidgetRef ref;

  const _HabitCard({required this.habit, required this.ref});

  @override
  Widget build(BuildContext context) {
    final isCompleted = habit.isCompletedToday();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => HabitDetailScreen(habit: habit)),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCompleted
              ? AppColors.success.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted
                ? AppColors.success.withValues(alpha: 0.4)
                : AppColors.glassBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.success.withValues(alpha: 0.15)
                    : AppColors.bg2,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(habit.category.emoji,
                    style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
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
                      decorationColor: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (habit.streak > 0) ...[
                        const Text('🔥', style: TextStyle(fontSize: 11)),
                        const SizedBox(width: 3),
                        Text(
                          '${habit.streak} day streak',
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 11,
                            color: AppColors.warning,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        '+${habit.pointsPerCompletion} pts',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 11,
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Toggle button
            GestureDetector(
              onTap: () async {
                await ref
                    .read(firestoreServiceProvider)
                    .toggleHabitCompletion(habit);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.success : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isCompleted
                        ? AppColors.success
                        : AppColors.textTertiary,
                    width: 2,
                  ),
                ),
                child: isCompleted
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 20)
                    : null,
              ),
            ),

            const SizedBox(width: 8),
            const Icon(Icons.chevron_right,
                color: AppColors.textTertiary, size: 20),
          ],
        ),
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAddHabit;

  const _EmptyState({required this.onAddHabit});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Center(
                child: Text('✨', style: TextStyle(fontSize: 56)),
              ),
            )
                .animate()
                .scale(begin: const Offset(0.5, 0.5))
                .fadeIn(duration: 600.ms),
            const SizedBox(height: 32),
            Text(
              'No habits yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),
            Text(
              'Add your first habit and start building streaks. Every day counts.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 32),
            GradientButton(
              text: 'Add First Habit',
              onPressed: onAddHabit,
              width: 220,
              icon: const Icon(Icons.add_rounded,
                  color: Colors.white, size: 20),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
          ],
        ),
      ),
    );
  }
}

// ── Add Habit Sheet ───────────────────────────────────────────────────────────

class _AddHabitSheet extends StatefulWidget {
  final String userId;
  final WidgetRef ref;

  const _AddHabitSheet({required this.userId, required this.ref});

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  HabitCategory _selectedCategory = HabitCategory.custom;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final habit = HabitModel(
        id: const Uuid().v4(),
        userId: widget.userId,
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        category: _selectedCategory,
        createdAt: DateTime.now(),
      );
      await widget.ref.read(firestoreServiceProvider).createHabit(habit);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.bg1,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textDisabled,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('New Habit',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 20),

            TextField(
              controller: _nameCtrl,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontFamily: 'Outfit'),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. No social media before 10am',
                prefixIcon:
                    Icon(Icons.edit_outlined, color: AppColors.textTertiary),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _descCtrl,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontFamily: 'Outfit'),
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                prefixIcon:
                    Icon(Icons.notes_outlined, color: AppColors.textTertiary),
              ),
            ),
            const SizedBox(height: 20),

            Text('Category', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HabitCategory.values.map((cat) {
                final selected = _selectedCategory == cat;
                return PillChip(
                  label: '${cat.emoji} ${cat.displayName}',
                  isSelected: selected,
                  onTap: () => setState(() => _selectedCategory = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            GradientButton(
              text: 'Create Habit',
              onPressed: _saving ? null : _save,
              isLoading: _saving,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
