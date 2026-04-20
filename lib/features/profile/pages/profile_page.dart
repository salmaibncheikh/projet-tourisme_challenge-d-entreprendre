import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final user = state.currentUser;
    final governorateLookup = {
      for (final governorate in state.governorates) governorate.id: governorate.name,
    };

    if (user == null) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: EmptyStateView(
            title: 'Sign in to unlock your profile',
            message:
                'Save interests, sync favorites, create personal itineraries, and store bookings in one profile.',
            actionLabel: 'Open sign in',
            onAction: () => context.go('/auth'),
          ),
        ),
      );
    }

    final confirmedBookings = state.bookings
        .where((booking) => booking.status == BookingStatus.confirmed)
        .toList();
    final confirmedPlaceIds = confirmedBookings
        .expand((booking) => booking.items.map((item) => item.placeId))
        .toSet();
    final supportedPartners = state.places
        .where(
          (place) =>
              confirmedPlaceIds.contains(place.id) && place.isLocalPartner,
        )
        .length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.mediterraneanBlue,
                    child: Text(
                      user.initials,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.fullName,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontSize: 30,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user.isGuest ? 'Guest explorer' : user.email,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  InfoPill(
                    icon: Icons.public_rounded,
                    label: user.country,
                    backgroundColor: AppColors.sand,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Confirmed bookings',
                  value: confirmedBookings.length.toString(),
                  icon: Icons.receipt_long_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Local partners supported',
                  value: supportedPartners.toString(),
                  icon: Icons.handshake_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Visitor profile',
            subtitle:
                'These choices are captured after first sign-up and power the personalization across the app.',
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Travel style: ${formatTravelStyle(user.travelStyle)}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: user.interests
                        .map(
                          (interest) => InfoPill(
                            icon: iconForTravelTheme(interest),
                            label: interest.label,
                            backgroundColor: colorForTravelTheme(interest).withOpacity(0.14),
                            foregroundColor: colorForTravelTheme(interest),
                          ),
                        )
                        .toList(),
                  ),
                  if (user.preferredGovernorateIds.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Preferred regions',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: user.preferredGovernorateIds
                          .map(
                            (id) => InfoPill(
                              icon: Icons.location_on_rounded,
                              label: governorateLookup[id] ?? id,
                              backgroundColor: AppColors.mist,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => context.push('/bookings'),
                  child: const Text('My bookings'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.go('/planner'),
                  child: const Text('Plan a trip'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (user.isGuest)
            FilledButton(
              onPressed: () => context.go('/auth?mode=signup'),
              child: const Text('Create full account'),
            )
          else
            OutlinedButton(
              onPressed: () async {
                await ref.read(appControllerProvider.notifier).signOut();
                if (!context.mounted) {
                  return;
                }
                context.go('/auth');
              },
              child: const Text('Sign out'),
            ),
        ],
      ),
    );
  }
}
