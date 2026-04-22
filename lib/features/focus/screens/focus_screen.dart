import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/session_model.dart';
import '../../../core/services/providers.dart';
import '../../../shared/widgets/shared_widgets.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen>
    with WidgetsBindingObserver {
  int _selectedMinutes = 25;
  bool _strictMode = false;
  bool _isRunning = false;
  int _secondsLeft = 0;
  int _totalSeconds = 0;
  Timer? _timer;
  String? _sessionId;
  bool _sessionAbandoned = false;

  final List<int> _presets = [15, 25, 45, 60, 90, 120];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _secondsLeft = _selectedMinutes * 60;
    _totalSeconds = _secondsLeft;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isRunning && state == AppLifecycleState.paused && _strictMode) {
      // Session fail — strict mode
      _failSession();
    }
  }

  Future<void> _startSession() async {
    HapticFeedback.heavyImpact();
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final session = FocusSession(
      id: const Uuid().v4(),
      userId: user.uid,
      durationMinutes: _selectedMinutes,
      strictMode: _strictMode,
      startedAt: DateTime.now(),
    );

    _sessionId =
        await ref.read(firestoreServiceProvider).startFocusSession(session);

    setState(() {
      _isRunning = true;
      _sessionAbandoned = false;
      _secondsLeft = _selectedMinutes * 60;
      _totalSeconds = _secondsLeft;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        t.cancel();
        _completeSession();
      }
    });
  }

  Future<void> _completeSession() async {
    HapticFeedback.heavyImpact();
    _timer?.cancel();
    final completedMinutes = _selectedMinutes;
    final points = (completedMinutes / 10).ceil() * 5;

    if (_sessionId != null) {
      await ref.read(firestoreServiceProvider).completeFocusSession(
            _sessionId!,
            completedMinutes,
            points,
          );
    }

    setState(() {
      _isRunning = false;
      _secondsLeft = _selectedMinutes * 60;
    });

    if (mounted) {
      _showCompletionDialog(points);
    }
  }

  Future<void> _failSession() async {
    _timer?.cancel();
    final elapsed = _totalSeconds - _secondsLeft;
    final completedMinutes = (elapsed / 60).floor();

    if (_sessionId != null) {
      await ref
          .read(firestoreServiceProvider)
          .failFocusSession(_sessionId!, completedMinutes);
    }

    setState(() {
      _isRunning = false;
      _sessionAbandoned = true;
      _secondsLeft = _selectedMinutes * 60;
    });
  }

  void _showCompletionDialog(int points) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CompletionDialog(
        minutes: _selectedMinutes,
        points: points,
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  String get _timeDisplay {
    final mins = _secondsLeft ~/ 60;
    final secs = _secondsLeft % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  double get _progress =>
      _totalSeconds > 0 ? 1 - (_secondsLeft / _totalSeconds) : 0;

  @override
  Widget build(BuildContext context) {
    final isPremium =
        ref.watch(currentUserModelProvider).value?.isPremium ?? false;

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: const Text('Focus Mode'),
        actions: [
          if (!_isRunning)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  const Text(
                    'Strict',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Switch(
                    value: _strictMode,
                    onChanged: isPremium
                        ? (v) => setState(() => _strictMode = v)
                        : (v) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    '🔒 Strict Mode is a Premium feature'),
                              ),
                            );
                          },
                  ),
                ],
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 24),

              // Abandoned warning
              if (_sessionAbandoned)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.4)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          color: AppColors.accent, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Session abandoned. Stay focused next time! 💪',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 13,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.3),

              // Timer display
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Ring timer
                    SizedBox(
                      width: 260,
                      height: 260,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Track
                          CustomPaint(
                            size: const Size(260, 260),
                            painter: _TimerRingPainter(
                              progress: 1,
                              color: AppColors.surfaceLight,
                              strokeWidth: 14,
                            ),
                          ),
                          // Progress
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: _progress),
                            duration: const Duration(milliseconds: 500),
                            builder: (_, val, __) => CustomPaint(
                              size: const Size(260, 260),
                              painter: _TimerRingPainter(
                                progress: val,
                                color: _isRunning
                                    ? AppColors.primary
                                    : AppColors.textDisabled,
                                strokeWidth: 14,
                                hasShadow: _isRunning,
                              ),
                            ),
                          ),
                          // Time text
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _timeDisplay,
                                style: const TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 52,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isRunning
                                    ? (_strictMode
                                        ? '🔒 Strict Mode ON'
                                        : '🎯 Stay focused')
                                    : 'Choose your duration',
                                style: const TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 13,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Preset buttons (only when not running)
                    if (!_isRunning) ...[
                      Text(
                        'Duration',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: _presets.map((mins) {
                          final selected = _selectedMinutes == mins;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedMinutes = mins;
                                _secondsLeft = mins * 60;
                                _totalSeconds = mins * 60;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.glassBorder,
                                ),
                                boxShadow: selected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.4),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        )
                                      ]
                                    : null,
                              ),
                              child: Text(
                                '${mins}m',
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ] else
                      // Points preview
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          '+${(_selectedMinutes / 10).ceil() * 5} pts on completion',
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryLight,
                          ),
                        ),
                      ),

                    const SizedBox(height: 40),

                    // Start / Stop button
                    if (!_isRunning)
                      GradientButton(
                        text: 'Start Focus',
                        onPressed: _startSession,
                        icon: const Icon(Icons.play_arrow_rounded,
                            color: Colors.white, size: 22),
                      ).animate().fadeIn().slideY(begin: 0.3)
                    else
                      OutlinedButton.icon(
                        onPressed: _failSession,
                        icon: const Icon(Icons.stop_rounded,
                            color: AppColors.accent),
                        label: const Text(
                          'End Session',
                          style: TextStyle(color: AppColors.accent),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                          side: const BorderSide(color: AppColors.accent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ).animate().fadeIn(),
                  ],
                ),
              ),

              // Recent sessions
              if (!_isRunning)
                _RecentSessionsList()
                    .animate()
                    .fadeIn(delay: 400.ms)
                    .slideY(begin: 0.3),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Timer ring painter ────────────────────────────────────────────────────────

class _TimerRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;
  final bool hasShadow;

  _TimerRingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    this.hasShadow = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (hasShadow) {
      final shadowPaint = Paint()
        ..color = color.withValues(alpha: 0.3)
        ..strokeWidth = strokeWidth + 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter =
            MaskFilter.blur(BlurStyle.normal, strokeWidth * 0.6);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -1.5708,
        progress * 6.2832,
        false,
        shadowPaint,
      );
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708,
      progress * 6.2832,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_TimerRingPainter old) => old.progress != progress;
}

// ── Recent Sessions ───────────────────────────────────────────────────────────

class _RecentSessionsList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(recentSessionsProvider);

    return sessions.when(
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();
        final recent = list.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Recent Sessions',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            ...recent.map((s) => _SessionTile(session: s)),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _SessionTile extends StatelessWidget {
  final FocusSession session;

  const _SessionTile({required this.session});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: session.completed
                  ? AppColors.success.withValues(alpha: 0.15)
                  : AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              session.completed ? Icons.check_circle : Icons.cancel,
              color:
                  session.completed ? AppColors.success : AppColors.accent,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${session.durationMinutes} min session',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  session.completed
                      ? 'Completed · +${session.pointsEarned} pts'
                      : 'Abandoned after ${session.completedMinutes}m',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 11,
                    color: session.completed
                        ? AppColors.success
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _timeAgo(session.startedAt),
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

// ── Completion Dialog ─────────────────────────────────────────────────────────

class _CompletionDialog extends StatelessWidget {
  final int minutes;
  final int points;
  final VoidCallback onClose;

  const _CompletionDialog({
    required this.minutes,
    required this.points,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bg2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppColors.scoreGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child:
                  const Center(child: Text('🎉', style: TextStyle(fontSize: 40))),
            )
                .animate()
                .scale(begin: const Offset(0.5, 0.5))
                .fadeIn(duration: 400.ms),
            const SizedBox(height: 20),
            Text(
              'Session Complete!',
              style: Theme.of(context).textTheme.headlineSmall,
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 8),
            Text(
              'You focused for $minutes minutes 🔥',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.scoreGradient,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                '+$points Dopamine Points',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.8, 0.8)),
            const SizedBox(height: 24),
            GradientButton(
              text: 'Awesome!',
              onPressed: onClose,
            ).animate().fadeIn(delay: 500.ms),
          ],
        ),
      ),
    );
  }
}
