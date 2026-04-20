import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

class ItineraryPage extends ConsumerWidget {
  const ItineraryPage({
    super.key,
    required this.itineraryId,
  });

  final String itineraryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final itinerary = state.itineraries.cast<Itinerary?>().firstWhere(
          (item) => item?.id == itineraryId,
          orElse: () => null,
        );

    if (itinerary == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Trip plan')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: EmptyStateView(
            title: 'Itinerary not found',
            message: 'The selected trip plan could not be loaded.',
          ),
        ),
      );
    }

    final governorateLookup = {
      for (final governorate in state.governorates) governorate.id: governorate.name,
    };
    final placeLookup = {
      for (final place in state.places) place.id: place,
    };
    final itineraryPlaces = itinerary.placeIds
        .map((id) => placeLookup[id])
        .whereType<Place>()
        .toList();
    final existingBooking = state.bookings.cast<Booking?>().firstWhere(
          (item) => item?.bookedFromItineraryId == itinerary.id,
          orElse: () => null,
        );
    final groupedItems = <int, List<ItineraryStop>>{};
    for (final item in itinerary.items) {
      groupedItems.putIfAbsent(item.dayNumber, () => []);
      groupedItems[item.dayNumber]!.add(item);
    }

    final localPartnerBudget = itinerary.totalEstimatedCost * (itinerary.localImpactScore / 100);
    final artisansIncluded = itineraryPlaces
        .where((place) => place.category == PlaceCategory.artisan)
        .length;
    final localPartnersSupported = itineraryPlaces
        .where((place) => place.isLocalPartner)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Trip plan dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    itinerary.title,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontSize: 30,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(itinerary.summary, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      InfoPill(
                        icon: Icons.calendar_month_rounded,
                        label:
                            '${formatShortDate(itinerary.startDate)} - ${formatShortDate(itinerary.endDate)}',
                      ),
                      InfoPill(
                        icon: Icons.group_rounded,
                        label: '${itinerary.travelersCount} travelers',
                      ),
                      InfoPill(
                        icon: iconForTravelTheme(itinerary.theme),
                        label: itinerary.theme.label,
                      ),
                    ],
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
                  label: 'Estimated total',
                  value: formatCurrency(itinerary.totalEstimatedCost),
                  icon: Icons.payments_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Local impact',
                  value: '${itinerary.localImpactScore.toStringAsFixed(0)}%',
                  icon: Icons.handshake_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Governorates',
                  value: itinerary.governorateIds.length.toString(),
                  icon: Icons.map_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: 'Stops',
                  value: itinerary.items.length.toString(),
                  icon: Icons.route_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Route map',
            subtitle:
                'A mobile-ready placeholder block you can later swap for a real map package.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HKeyetnaImage(
                    path: 'assets/images/mockups/mini-map-placeholder.jpg',
                    height: 180,
                    width: double.infinity,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    formatGovernorateNames(
                      itinerary.governorateIds,
                      governorateLookup,
                    ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The final app can connect this section to an interactive map later without changing the itinerary architecture.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Budget breakdown',
            subtitle: 'A transparent preview before you convert the plan into a booking.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _BudgetRow(
                    label: 'Estimated total',
                    value: formatCurrency(itinerary.totalEstimatedCost),
                  ),
                  _BudgetRow(
                    label: 'Local spend estimate',
                    value: formatCurrency(localPartnerBudget),
                  ),
                  _BudgetRow(
                    label: 'Remaining vs planner budget',
                    value: formatCurrency(itinerary.budget - itinerary.totalEstimatedCost),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Local impact',
            subtitle: 'A clear social impact block for your itinerary and future booking summaries.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${itinerary.localImpactScore.toStringAsFixed(0)}% of this sample itinerary supports local Tunisia value chains.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      InfoPill(
                        icon: Icons.handshake_rounded,
                        label: '$localPartnersSupported local partners',
                      ),
                      InfoPill(
                        icon: Icons.palette_rounded,
                        label: '$artisansIncluded artisans included',
                      ),
                      InfoPill(
                        icon: Icons.favorite_rounded,
                        label: 'Impact message ready',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Day-by-day itinerary',
            subtitle: 'A mobile-friendly timeline generated from your trip request.',
          ),
          const SizedBox(height: 12),
          ...groupedItems.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Day ${entry.key}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      ...entry.value.map(
                        (item) {
                          final place = placeLookup[item.placeId];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppColors.sand,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    place == null
                                        ? Icons.place_rounded
                                        : iconForCategory(place.category),
                                    color: AppColors.mediterraneanBlue,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.startTime} - ${item.endTime}',
                                        style: Theme.of(context).textTheme.labelLarge,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.title,
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(item.notes),
                                      const SizedBox(height: 4),
                                      Text(
                                        formatCurrency(item.estimatedCost),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (itineraryPlaces.isNotEmpty) ...[
            const SectionHeader(
              title: 'Featured experiences',
              subtitle: 'Key places surfaced by the planner for this route.',
            ),
            const SizedBox(height: 12),
            ...itineraryPlaces.take(3).map(
              (place) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: PlaceCard(
                  place: place,
                  governorateName: governorateLookup[place.governorateId] ?? 'Tunisia',
                  isFavorite: state.favoritePlaceIds.contains(place.id),
                  onFavoriteToggle: () {
                    ref.read(appControllerProvider.notifier).toggleFavorite(place.id);
                  },
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.go('/planner'),
                  child: const Text('Customize'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () async {
                    try {
                      final booking = existingBooking ??
                          await ref.read(appControllerProvider.notifier).createBooking(
                                itineraryId: itinerary.id,
                              );
                      if (!context.mounted) {
                        return;
                      }
                      context.push('/payment/${booking.id}');
                    } catch (error) {
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error.toString().replaceFirst('Exception: ', ''),
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(existingBooking == null ? 'Book now' : 'Open booking'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
