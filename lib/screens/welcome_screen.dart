import 'package:flutter/material.dart';
import '../theme/quietra_theme.dart';
import '../widgets/quietra_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
  });

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QuietraColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const QuietraLogo(size: 68),
              const SizedBox(height: 24),
              const Text(
                'Quietra',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.0,
                  color: QuietraColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Manage neighbourhood noise log fairly',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: QuietraColors.primaryDark,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 28),
              const _PledgeItem(
                icon: Icons.schedule_rounded,
                title: 'Objective & calm records',
                subtitle:
                    'Capture timestamps, duration, and perceived level without heated language.',
              ),
              const SizedBox(height: 16),
              const _PledgeItem(
                icon: Icons.balance_rounded,
                title: 'Context comes first',
                subtitle:
                    'Distinguish one-off events and necessary work from recurring quiet-hours patterns.',
              ),
              const SizedBox(height: 16),
              const _PledgeItem(
                icon: Icons.shield_outlined,
                title: 'Respectful & private by default',
                subtitle:
                    'Use general area labels instead of exposing exact unit details when sharing summaries.',
              ),
              const Spacer(flex: 2),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: onGetStarted,
                  style: FilledButton.styleFrom(
                    backgroundColor: QuietraColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Get Started',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Stored locally on your device for calm community tracking.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: QuietraColors.inkSubtle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PledgeItem extends StatelessWidget {
  const _PledgeItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: QuietraColors.primarySoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: QuietraColors.primaryDark, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: QuietraColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: QuietraColors.inkMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
