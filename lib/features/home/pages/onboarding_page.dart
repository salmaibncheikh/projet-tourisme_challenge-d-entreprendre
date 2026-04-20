import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_controller.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _index = 0;

  static const _slides = [
    _OnboardingSlide(
      badge: 'DISCOVER DIFFERENTLY',
      title: 'See Tunisia beyond the usual stops.',
      subtitle:
          'Move from blue medinas to desert camps, artisan workshops, and nature escapes with one guided mobile companion.',
      imagePath: 'assets/images/onboarding/onboarding-1.jpg',
    ),
    _OnboardingSlide(
      badge: 'SUPPORT LOCAL COMMUNITIES',
      title: 'Book stays, meals, makers, and transport with impact.',
      subtitle:
          'HKEYETNA highlights verified local partners and shows how your budget supports the people behind each experience.',
      imagePath: 'assets/images/onboarding/onboarding-2.jpg',
    ),
    _OnboardingSlide(
      badge: 'PLAN WITH PURPOSE',
      title: 'Build a journey shaped around your interests.',
      subtitle:
          'Right after sign-up, choose your travel interests so the app can personalize home, explore, planning, and booking content.',
      imagePath: 'assets/images/onboarding/onboarding-3.jpg',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(appControllerProvider).currentUser;
    final isLast = _index == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  TextButton(
                    onPressed: () => context.go('/home'),
                    child: const Text('Skip'),
                  ),
                  const Spacer(),
                  Text(
                    'HKEYETNA',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.mediterraneanBlue,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 56),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemCount: _slides.length,
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            HKeyetnaImage(
                              path: slide.imagePath,
                              height: 320,
                              width: double.infinity,
                            ),
                            const SizedBox(height: 22),
                            InfoPill(
                              icon: Icons.auto_awesome_rounded,
                              label: slide.badge,
                              backgroundColor: AppColors.sand,
                              foregroundColor: AppColors.terracotta,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              slide.title,
                              style: Theme.of(context).textTheme.displayMedium,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              slide.subtitle,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _index == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _index == index
                          ? AppColors.mediterraneanBlue
                          : AppColors.mediterraneanBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () {
                  if (isLast) {
                    if (user == null) {
                      context.go('/auth?mode=signup');
                    } else if (user.onboardingCompleted) {
                      context.go('/home');
                    } else {
                      context.go('/interests');
                    }
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                    );
                  }
                },
                child: Text(isLast ? 'Start exploring' : 'Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });

  final String badge;
  final String title;
  final String subtitle;
  final String imagePath;
}
