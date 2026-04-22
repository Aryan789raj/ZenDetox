import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/providers.dart';
import '../../../shared/widgets/shared_widgets.dart';
import 'login_screen.dart';
import '../../dashboard/screens/main_shell.dart';
import '../../onboarding/screens/onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    _delayedNavigate();
  }

  Future<void> _delayedNavigate() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (mounted && !_navigated) {
      _navigate();
    }
  }

  void _navigate() {
    if (_navigated) return;
    _navigated = true;
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    authState.whenData((user) async {
      if (!_navigated) {
        _navigated = true;
        await Future.delayed(const Duration(milliseconds: 1800));
        if (!mounted) return;

        if (user == null) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
          return;
        }

        // Check onboarding
        final prefs = await SharedPreferences.getInstance();
        final onboardingDone = prefs.getBool('onboarding_complete') ?? false;

        if (!mounted) return;
        if (!onboardingDone) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainShell()),
          );
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(size: 72, showText: false)
                .animate()
                .scale(
                  begin: const Offset(0.3, 0.3),
                  duration: 700.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 400.ms),
            const SizedBox(height: 24),
            Column(
              children: [
                Text(
                  'Dopamine',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
                Text(
                  'Reset',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: AppColors.primaryLight,
                      ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Reclaim your focus. Own your day.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    letterSpacing: 0.5,
                  ),
            ).animate().fadeIn(delay: 700.ms),
            const SizedBox(height: 60),
            SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary.withValues(alpha: 0.6),
              ),
            ).animate().fadeIn(delay: 900.ms),
          ],
        ),
      ),
    );
  }
}
