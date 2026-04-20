import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common_widgets.dart';

class BookingCartPage extends ConsumerWidget {
  const BookingCartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final cartPlaces = state.places
        .where((place) => state.cartPlaceIds.contains(place.id) && place.isBookable)
        .toList();
    final total = cartPlaces.fold<double>(
      0,
      (sum, item) => sum + item.averagePrice,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Booking cart')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionHeader(
            title: 'Selected items',
            subtitle:
                'Bookable items include stays, transport, and activities added from place details or itineraries.',
          ),
          const SizedBox(height: 18),
          if (cartPlaces.isEmpty)
            EmptyStateView(
              title: 'Your cart is empty',
              message:
                  'Add at least one accommodation, activity, or transport option to continue.',
              actionLabel: 'Explore places',
              onAction: () => context.go('/explore'),
            )
          else ...[
            ...cartPlaces.map(
              (place) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        HKeyetnaImage(
                          path: place.imageUrl,
                          height: 86,
                          width: 86,
                          borderRadius: 18,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                place.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(place.category.label),
                              const SizedBox(height: 8),
                              Text(
                                formatCurrency(place.averagePrice),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            ref
                                .read(appControllerProvider.notifier)
                                .removePlaceFromCart(place.id);
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order summary', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    Text(
                      '${cartPlaces.length} items selected',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Estimated total: ${formatCurrency(total)}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () async {
                        try {
                          final booking = await ref
                              .read(appControllerProvider.notifier)
                              .createBooking();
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
                      child: const Text('Create booking'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
