import 'package:flutter/material.dart';
import '../theme/quietra_theme.dart';
import '../widgets/quietra_logo.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
  });

  final VoidCallback onGetStarted;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const int _pageCount = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pageCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onGetStarted();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pageCount - 1;

    return Scaffold(
      backgroundColor: QuietraColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with logo and Skip action
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 4),
              child: Row(
                children: [
                  const QuietraLogo(size: 36),
                  const SizedBox(width: 10),
                  const Text(
                    'Quietra',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: QuietraColors.ink,
                    ),
                  ),
                  const Spacer(),
                  if (!isLastPage)
                    TextButton(
                      onPressed: widget.onGetStarted,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: QuietraColors.inkMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Swipeable onboarding slides
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: const [
                  _OnboardingSlide(
                    badge: 'STEP 1 · SUBMIT',
                    badgeIcon: Icons.edit_note_rounded,
                    title: 'Submit objective noise reports',
                    description:
                        'Log what you heard with calm facts—timestamp, duration, perceived loudness, and fair context like one-off events or daytime work.',
                    highlights: [
                      'Auto-tags Quiet Hours entries',
                      'Balances facts with fair context',
                    ],
                    preview: _SubmitPreviewCard(),
                  ),
                  _OnboardingSlide(
                    badge: 'STEP 2 · VIEW',
                    badgeIcon: Icons.insights_rounded,
                    title: 'View patterns with clarity',
                    description:
                        'Browse your neighbourhood history with search and filters, and spot recurring quiet-hours trends at a glance.',
                    highlights: [
                      'Filter by noise source or status',
                      '7-day daytime vs. quiet-hours chart',
                    ],
                    preview: _ViewPreviewCard(),
                  ),
                  _OnboardingSlide(
                    badge: 'STEP 3 · ORGANIZE',
                    badgeIcon: Icons.folder_copy_outlined,
                    title: 'Organize & share fairly',
                    description:
                        'Track follow-up calmly from logged to resolved, hide exact unit details by default, and copy neutral summaries when needed.',
                    highlights: [
                      'Privacy-first general area labels',
                      'One-tap neutral summary report',
                    ],
                    preview: _OrganizePreviewCard(),
                  ),
                ],
              ),
            ),

            // Bottom indicator + navigation controls
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pageCount, (index) {
                      final active = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? QuietraColors.primary
                              : QuietraColors.border,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (_currentPage > 0) ...[
                        SizedBox(
                          height: 54,
                          child: OutlinedButton(
                            onPressed: _previousPage,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: QuietraColors.surface,
                              foregroundColor: QuietraColors.ink,
                              side: const BorderSide(
                                color: QuietraColors.border,
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Back',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: SizedBox(
                          height: 54,
                          child: FilledButton(
                            onPressed: _nextPage,
                            style: FilledButton.styleFrom(
                              backgroundColor: QuietraColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  isLastPage ? 'Get Started' : 'Continue',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  isLastPage
                                      ? Icons.check_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Manage neighbourhood noise log fairly',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: QuietraColors.inkSubtle,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.badge,
    required this.badgeIcon,
    required this.title,
    required this.description,
    required this.highlights,
    required this.preview,
  });

  final String badge;
  final IconData badgeIcon;
  final String title;
  final String description;
  final List<String> highlights;
  final Widget preview;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Visual card preview
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: QuietraColors.primarySoft.withAlpha(170),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: QuietraColors.primary.withAlpha(38),
              ),
            ),
            child: preview,
          ),
          const SizedBox(height: 26),

          // Step badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: QuietraColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: QuietraColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(badgeIcon, size: 15, color: QuietraColors.primaryDark),
                const SizedBox(width: 6),
                Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: QuietraColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: QuietraColors.ink,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              fontSize: 15,
              color: QuietraColors.inkMuted,
              height: 1.48,
            ),
          ),
          const SizedBox(height: 18),
          ...highlights.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: QuietraColors.primarySoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: QuietraColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: QuietraColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmitPreviewCard extends StatelessWidget {
  const _SubmitPreviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: QuietraColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: QuietraColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF5C6BC0).withAlpha(31),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.music_note_rounded,
                  color: Color(0xFF5C6BC0),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Music & Bass',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: QuietraColors.ink,
                      ),
                    ),
                    Text(
                      '10:40 PM · 30 min',
                      style: TextStyle(
                        fontSize: 12,
                        color: QuietraColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: QuietraColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Quiet Hours',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: QuietraColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              value: 0.65,
              minHeight: 8,
              backgroundColor: QuietraColors.surfaceMuted,
              valueColor: AlwaysStoppedAnimation<Color>(QuietraColors.amber),
            ),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 8,
            children: [
              _MiniTag(label: 'Moderate (~65 dB)'),
              _MiniTag(label: 'One-off event'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ViewPreviewCard extends StatelessWidget {
  const _ViewPreviewCard();

  @override
  Widget build(BuildContext context) {
    const heights = [26.0, 44.0, 18.0, 56.0, 32.0, 66.0, 28.0];
    const quietHeights = [10.0, 22.0, 8.0, 34.0, 14.0, 40.0, 12.0];
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: QuietraColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: QuietraColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                'Weekly Overview',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: QuietraColors.ink,
                ),
              ),
              Spacer(),
              _MiniTag(label: 'Last 7 days'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 86,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(labels.length, (i) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 16,
                      height: heights[i],
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        color: QuietraColors.amber.withAlpha(185),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Container(
                        width: 16,
                        height: quietHeights[i],
                        decoration: BoxDecoration(
                          color: QuietraColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: QuietraColors.inkMuted,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrganizePreviewCard extends StatelessWidget {
  const _OrganizePreviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: QuietraColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: QuietraColors.border),
      ),
      child: const Column(
        children: [
          _StatusStepRow(
            icon: Icons.edit_outlined,
            label: 'Logged objectively',
            tag: 'Logged',
            color: QuietraColors.slate,
            bg: QuietraColors.slateSoft,
          ),
          SizedBox(height: 10),
          _StatusStepRow(
            icon: Icons.visibility_off_outlined,
            label: 'Area kept private',
            tag: 'Shared',
            color: QuietraColors.amber,
            bg: QuietraColors.amberSoft,
          ),
          SizedBox(height: 10),
          _StatusStepRow(
            icon: Icons.check_circle_outline_rounded,
            label: 'Calmly followed up',
            tag: 'Resolved',
            color: QuietraColors.calm,
            bg: QuietraColors.calmSoft,
          ),
        ],
      ),
    );
  }
}

class _StatusStepRow extends StatelessWidget {
  const _StatusStepRow({
    required this.icon,
    required this.label,
    required this.tag,
    required this.color,
    required this.bg,
  });

  final IconData icon;
  final String label;
  final String tag;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: QuietraColors.ink,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            tag,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: QuietraColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: QuietraColors.inkMuted,
        ),
      ),
    );
  }
}
