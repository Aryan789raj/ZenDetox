import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/providers.dart';
import '../../../shared/widgets/shared_widgets.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserModelProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: const Text('Go Premium'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            _PremiumHeader()
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: -0.2),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Features comparison
                  _FeaturesCard()
                      .animate()
                      .fadeIn(delay: 200.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 20),

                  // Plans
                  Text(
                    'Choose Your Plan',
                    style: Theme.of(context).textTheme.titleLarge,
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 12),

                  _PlanCard(
                    title: 'Monthly',
                    price: '\$4.99',
                    period: '/month',
                    badge: null,
                    onTap: () => _subscribe(context, 'monthly'),
                  ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.2),
                  const SizedBox(height: 10),

                  _PlanCard(
                    title: 'Yearly',
                    price: '\$29.99',
                    period: '/year',
                    badge: 'BEST VALUE • Save 50%',
                    savingsNote: 'Only \$2.50/month',
                    onTap: () => _subscribe(context, 'yearly'),
                    isHighlighted: true,
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),

                  const SizedBox(height: 20),

                  // Free trial note
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: AppColors.scoreGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.card_giftcard_rounded,
                              color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '7-Day Free Trial',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Try everything free. Cancel anytime before trial ends.',
                                style:
                                    Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 450.ms),
                  const SizedBox(height: 20),

                  // Testimonials
                  _Testimonials()
                      .animate()
                      .fadeIn(delay: 500.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 20),

                  // Legal
                  Text(
                    'Prices shown in USD. Subscriptions auto-renew. Cancel anytime via Play Store settings.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 600.ms),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _subscribe(BuildContext context, String plan) {
    // In production: use in_app_purchase to trigger Google Play billing
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Opening ${plan == 'yearly' ? 'Yearly' : 'Monthly'} subscription…'),
        backgroundColor: AppColors.primary,
      ),
    );
  }
}

// ── Premium Header ────────────────────────────────────────────────────────────

class _PremiumHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF0A0A1F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          // Crown
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: AppColors.fireGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.warning.withValues(alpha: 0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Center(
                child: Text('⚡', style: TextStyle(fontSize: 48))),
          )
              .animate()
              .scale(begin: const Offset(0.6, 0.6))
              .fadeIn(duration: 500.ms),
          const SizedBox(height: 20),
          Text(
            'Unlock Your Full\nPotential',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Get unlimited app blocking, advanced analytics,\nand strict mode to transform your habits.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Features Card ─────────────────────────────────────────────────────────────

class _FeaturesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const features = [
      _Feature('Unlimited app blocking', true, true),
      _Feature('Advanced analytics (30 days)', false, true),
      _Feature('Strict Focus Mode', false, true),
      _Feature('Custom challenges', false, true),
      _Feature('Basic habits', true, true),
      _Feature('Weekly stats', true, true),
      _Feature('Unlimited history', false, true),
      _Feature('Priority support', false, true),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          // Header row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(
                  flex: 3,
                  child: Text(
                    'Feature',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
                _HeaderCell('Free', AppColors.textTertiary),
                _HeaderCell('Pro', AppColors.warning),
              ],
            ),
          ),
          const Divider(height: 1),
          ...features.map((f) => _FeatureRow(feature: f)),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final Color color;

  const _HeaderCell(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Outfit',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _Feature {
  final String name;
  final bool freeHas;
  final bool premiumHas;

  const _Feature(this.name, this.freeHas, this.premiumHas);
}

class _FeatureRow extends StatelessWidget {
  final _Feature feature;

  const _FeatureRow({required this.feature});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.glassBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              feature.name,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          SizedBox(
            width: 56,
            child: Center(
              child: Icon(
                feature.freeHas ? Icons.check_circle : Icons.remove_circle,
                color: feature.freeHas
                    ? AppColors.success
                    : AppColors.textDisabled,
                size: 20,
              ),
            ),
          ),
          SizedBox(
            width: 56,
            child: Center(
              child: Icon(
                feature.premiumHas ? Icons.check_circle : Icons.remove_circle,
                color: feature.premiumHas
                    ? AppColors.warning
                    : AppColors.textDisabled,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Plan Card ─────────────────────────────────────────────────────────────────

class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final String period;
  final String? badge;
  final String? savingsNote;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _PlanCard({
    required this.title,
    required this.price,
    required this.period,
    this.badge,
    this.savingsNote,
    this.isHighlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: isHighlighted
              ? LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.2),
                    AppColors.secondary.withValues(alpha: 0.1),
                  ],
                )
              : null,
          color: isHighlighted ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isHighlighted ? AppColors.primary : AppColors.glassBorder,
            width: isHighlighted ? 1.5 : 1,
          ),
          boxShadow: isHighlighted
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (badge != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: AppColors.fireGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badge!,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (savingsNote != null)
                    Text(
                      savingsNote!,
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        color: AppColors.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: price,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextSpan(
                        text: period,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 13,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isHighlighted
                        ? AppColors.primaryGradient
                        : null,
                    color: isHighlighted ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: isHighlighted
                        ? null
                        : Border.all(color: AppColors.glassBorder),
                  ),
                  child: Text(
                    'Start Trial',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isHighlighted
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Testimonials ──────────────────────────────────────────────────────────────

class _Testimonials extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const reviews = [
      _Review(
        name: 'Sarah K.',
        text: '"I reduced my screen time from 8h to 2h in just 2 weeks. This app literally changed my life."',
        stars: 5,
      ),
      _Review(
        name: 'Marcus T.',
        text: '"The dopamine score is addictive in the best way. I actually want to put my phone down now."',
        stars: 5,
      ),
    ];

    return Column(
      children: reviews.map((r) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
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
                  Text(
                    r.name,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: List.generate(
                      r.stars,
                      (_) => const Icon(Icons.star_rounded,
                          color: AppColors.warning, size: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                r.text,
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _Review {
  final String name;
  final String text;
  final int stars;

  const _Review({
    required this.name,
    required this.text,
    required this.stars,
  });
}
