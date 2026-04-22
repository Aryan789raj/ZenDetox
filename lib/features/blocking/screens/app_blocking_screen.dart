import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/session_model.dart';
import '../../../core/services/providers.dart';
import '../../../core/services/native_bridge_service.dart';
import '../../../shared/widgets/shared_widgets.dart';

class AppBlockingScreen extends ConsumerWidget {
  const AppBlockingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blockedAppsAsync = ref.watch(blockedAppsProvider);
    final userAsync = ref.watch(currentUserModelProvider);
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: const Text('App Blocking'),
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
            const SizedBox(height: 8),

            // Header card
            _BlockingHeaderCard()
                .animate()
                .fadeIn()
                .slideY(begin: 0.2),
            const SizedBox(height: 20),

            // Permission Setup
            _PermissionSetupCard()
                .animate()
                .fadeIn(delay: 100.ms)
                .slideY(begin: 0.2),
            const SizedBox(height: 20),

            // Blocked Apps list
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Blocked Apps',
                    style: Theme.of(context).textTheme.titleLarge),
                userAsync.when(
                  data: (user) => GestureDetector(
                    onTap: () => _showAddAppSheet(
                        context, ref, authState.value?.uid ?? '',
                        isPremium: user?.isPremium ?? false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Add App',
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
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),

            blockedAppsAsync.when(
              data: (apps) {
                if (apps.isEmpty) {
                  return _EmptyBlockedApps()
                      .animate()
                      .fadeIn(delay: 300.ms)
                      .slideY(begin: 0.2);
                }
                return Column(
                  children: apps.asMap().entries.map((entry) {
                    return _BlockedAppTile(
                      app: entry.value,
                      ref: ref,
                    )
                        .animate()
                        .fadeIn(
                            delay: Duration(
                                milliseconds: 300 + entry.key * 60))
                        .slideX(begin: 0.2);
                  }).toList(),
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (_, __) =>
                  const Text('Failed to load blocked apps'),
            ),

            // Free tier note
            userAsync.when(
              data: (user) => !( user?.isPremium ?? false)
                  ? _FreeTierNote()
                      .animate()
                      .fadeIn(delay: 500.ms)
                      .slideY(begin: 0.2)
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _showAddAppSheet(
      BuildContext context, WidgetRef ref, String userId,
      {required bool isPremium}) {
    final blockedApps = ref.read(blockedAppsProvider).value ?? [];
    if (!isPremium && blockedApps.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              '🔒 Free plan: max 5 blocked apps. Upgrade to Premium for unlimited.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddAppSheet(userId: userId, ref: ref),
    );
  }
}

// ── Header Card ───────────────────────────────────────────────────────────────

class _BlockingHeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withValues(alpha: 0.15),
            AppColors.primary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.shield_rounded,
                color: AppColors.accent, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'App Shield',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Block distracting apps to protect your dopamine score',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Permission Card ───────────────────────────────────────────────────────────

class _PermissionSetupCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.settings_outlined,
                  color: AppColors.secondary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Required Permissions',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _PermissionRow(
            icon: Icons.accessibility_new_rounded,
            title: 'Accessibility Service',
            subtitle: 'Detects foreground apps to block them',
            color: AppColors.primary,
            onSetup: () => _openAccessibilitySettings(),
          ),
          const SizedBox(height: 8),
          _PermissionRow(
            icon: Icons.bar_chart_rounded,
            title: 'Usage Access',
            subtitle: 'Reads screen time data for scoring',
            color: AppColors.secondary,
            onSetup: () => _openUsageAccessSettings(),
          ),
        ],
      ),
    );
  }

  void _openAccessibilitySettings() async {
    await NativeBridgeService.openAccessibilitySettings();
  }

  void _openUsageAccessSettings() async {
    await NativeBridgeService.openUsageAccessSettings();
  }
}

class _PermissionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onSetup;

  const _PermissionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onSetup,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onSetup,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          ),
          child: const Text('Setup', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}

// ── Blocked App Tile ──────────────────────────────────────────────────────────

class _BlockedAppTile extends StatelessWidget {
  final dynamic app;
  final WidgetRef ref;

  const _BlockedAppTile({required this.app, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.block_rounded,
                color: AppColors.accent, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.appName,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Blocked ${app.blockedCount}x today',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Remove Block?'),
                  content: Text(
                      'Stop blocking "${app.appName}"?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Remove',
                          style: TextStyle(color: AppColors.accent)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref
                    .read(firestoreServiceProvider)
                    .removeBlockedApp(app.id);
              }
            },
            icon: const Icon(Icons.delete_outline,
                color: AppColors.accent, size: 20),
          ),
        ],
      ),
    );
  }
}

class _EmptyBlockedApps extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          const Text('📵', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text(
            'No blocked apps',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Add distracting apps to block them automatically',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _FreeTierNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded,
              color: AppColors.warning, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Free plan: max 5 blocked apps. Upgrade to Pro for unlimited blocking.',
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13,
                color: AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Add App Sheet ─────────────────────────────────────────────────────────────

class _AddAppSheet extends StatefulWidget {
  final String userId;
  final WidgetRef ref;

  const _AddAppSheet({required this.userId, required this.ref});

  @override
  State<_AddAppSheet> createState() => _AddAppSheetState();
}

class _AddAppSheetState extends State<_AddAppSheet> {
  final _nameCtrl = TextEditingController();
  final _packageCtrl = TextEditingController();
  bool _saving = false;

  // Common distracting apps
  final List<Map<String, String>> _suggestions = [
    {'name': 'Instagram', 'package': 'com.instagram.android'},
    {'name': 'TikTok', 'package': 'com.zhiliaoapp.musically'},
    {'name': 'YouTube', 'package': 'com.google.android.youtube'},
    {'name': 'Twitter / X', 'package': 'com.twitter.android'},
    {'name': 'Snapchat', 'package': 'com.snapchat.android'},
    {'name': 'Facebook', 'package': 'com.facebook.katana'},
    {'name': 'Reddit', 'package': 'com.reddit.frontpage'},
    {'name': 'Netflix', 'package': 'com.netflix.mediaclient'},
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _packageCtrl.dispose();
    super.dispose();
  }

  Future<void> _addApp(String name, String packageName) async {
    setState(() => _saving = true);
    try {
      final app = _buildApp(name, packageName);
      await widget.ref.read(firestoreServiceProvider).addBlockedApp(app);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  BlockedApp _buildApp(String name, String packageName) {
    return BlockedApp(
      id: '', // Firestore will auto-generate
      userId: widget.userId,
      appName: name,
      packageName: packageName,
      addedAt: DateTime.now(),
    );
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
            Text('Block an App',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Select from popular apps or enter package name',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),

            // Suggestions
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _suggestions.map((app) {
                return GestureDetector(
                  onTap: _saving
                      ? null
                      : () => _addApp(app['name']!, app['package']!),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Text(
                      app['name']!,
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
