import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_controller.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appControllerProvider);
    final user = appState.currentUser;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      const HKeyetnaImage(
                        path: 'assets/images/mockups/splash-hero.jpg',
                        height: 300,
                        width: double.infinity,
                        borderRadius: 28,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'HKEYETNA',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: AppColors.mediterraneanBlue,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Explore Tunisia with curated local stays, artisan stories, and personalized journeys.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: () {
                          if (user != null && user.onboardingCompleted) {
                            context.go('/home');
                          } else {
                            context.go('/onboarding');
                          }
                        },
                        child: Text(
                          user != null && user.onboardingCompleted
                              ? 'Continue journey'
                              : 'Get started',
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => context.go('/auth?mode=signup'),
                        child: const Text('Sign up'),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (appState.isLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
