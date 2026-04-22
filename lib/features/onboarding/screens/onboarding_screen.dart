import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/providers.dart';
import '../../../shared/widgets/shared_widgets.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;
  final List<String> _selectedGoals = [];
  bool _saving = false;

  final List<_OnboardingPage> _pages = [
    _OnboardingPage(
      title: 'Break Free From\nDopamine Loops',
      subtitle:
          'Your brain is being hijacked by infinite scroll, notifications, and algorithm-driven content. It\'s time to take back control.',
      emoji: '🧠',
      gradient: [Color(0xFF7C3AED), Color(0xFF9F67FF)],
    ),
    _OnboardingPage(
      title: 'Build Habits That\nActually Stick',
      subtitle:
          'Science-backed streaks and a live Dopamine Score keep you accountable every single day.',
      emoji: '🔥',
      gradient: [Color(0xFF06B6D4), Color(0xFF7C3AED)],
    ),
    _OnboardingPage(
      title: 'Block. Focus.\nWin.',
      subtitle:
          'Lock distracting apps, enter deep focus mode, and watch your score climb to 100.',
      emoji: '🎯',
      gradient: [Color(0xFF10B981), Color(0xFF06B6D4)],
    ),
  ];

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _showGoalsSheet();
    }
  }

  void _showGoalsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _GoalsSheet(
        selectedGoals: _selectedGoals,
        onContinue: (goals) {
          Navigator.pop(ctx);
          _selectedGoals
            ..clear()
            ..addAll(goals);
          _finishOnboarding();
        },
      ),
    );
  }

  Future<void> _finishOnboarding() async {
    setState(() => _saving = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);

    final user = ref.read(authStateProvider).value;
    if (user != null && _selectedGoals.isNotEmpty) {
      await ref
          .read(firestoreServiceProvider)
          .updateUserGoals(user.uid, _selectedGoals);
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_saving) {
      return const Scaffold(
        backgroundColor: AppColors.bg0,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: Stack(
        children: [
          // Background glow
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Column(
            children: [
              // Skip
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextButton(
                      onPressed: _finishOnboarding,
                      child: const Text('Skip'),
                    ),
                  ),
                ),
              ),

              // Pages
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemCount: _pages.length,
                  itemBuilder: (ctx, i) => _OnboardingPageWidget(
                    page: _pages[i],
                    isActive: _currentPage == i,
                  ),
                ),
              ),

              // Dots + button
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 40),
                child: Column(
                  children: [
                    // Page indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == i ? 24 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _currentPage == i
                                ? AppColors.primary
                                : AppColors.textDisabled,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    GradientButton(
                      text: _currentPage < _pages.length - 1
                          ? 'Continue'
                          : 'Get Started',
                      onPressed: _next,
                      icon: Icon(
                        _currentPage < _pages.length - 1
                            ? Icons.arrow_forward_rounded
                            : Icons.rocket_launch_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage {
  final String title;
  final String subtitle;
  final String emoji;
  final List<Color> gradient;

  const _OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.gradient,
  });
}

class _OnboardingPageWidget extends StatelessWidget {
  final _OnboardingPage page;
  final bool isActive;

  const _OnboardingPageWidget({required this.page, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Emoji circle
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: isActive ? 160 : 120,
            height: isActive ? 160 : 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: page.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: page.gradient[0].withValues(alpha: 0.4),
                        blurRadius: 40,
                        spreadRadius: 10,
                      )
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                page.emoji,
                style: TextStyle(fontSize: isActive ? 72 : 52),
              ),
            ),
          ),
          const SizedBox(height: 48),
          Text(
            page.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
            textAlign: TextAlign.center,
          ).animate(target: isActive ? 1 : 0).fadeIn().slideY(begin: 0.3),
          const SizedBox(height: 20),
          Text(
            page.subtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
            textAlign: TextAlign.center,
          ).animate(target: isActive ? 1 : 0).fadeIn(delay: 100.ms),
        ],
      ),
    );
  }
}

class _GoalsSheet extends StatefulWidget {
  final List<String> selectedGoals;
  final void Function(List<String>) onContinue;

  const _GoalsSheet({
    required this.selectedGoals,
    required this.onContinue,
  });

  @override
  State<_GoalsSheet> createState() => _GoalsSheetState();
}

class _GoalsSheetState extends State<_GoalsSheet> {
  late List<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.selectedGoals);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg1,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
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
          Text(
            'What are your goals?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Select all that apply',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppStrings.userGoals.map((goal) {
              final selected = _selected.contains(goal);
              return PillChip(
                label: goal,
                isSelected: selected,
                onTap: () => setState(() {
                  if (selected) {
                    _selected.remove(goal);
                  } else {
                    _selected.add(goal);
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          GradientButton(
            text: 'Start Detox',
            onPressed: _selected.isEmpty
                ? null
                : () => widget.onContinue(_selected),
            icon: const Icon(Icons.rocket_launch_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
