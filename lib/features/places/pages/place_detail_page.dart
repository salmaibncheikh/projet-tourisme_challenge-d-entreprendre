import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

class PlaceDetailPage extends ConsumerWidget {
  const PlaceDetailPage({
    super.key,
    required this.placeId,
  });

  final String placeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final place = state.places.cast<Place?>().firstWhere(
          (item) => item?.id == placeId,
          orElse: () => null,
        );

    if (place == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Place')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: EmptyStateView(
            title: 'Place not found',
            message: 'The selected experience could not be loaded.',
          ),
        ),
      );
    }

    final governorate = state.governorates.firstWhere(
      (item) => item.id == place.governorateId,
    );
    final gallery = place.galleryUrls.isEmpty ? [place.imageUrl] : place.galleryUrls;

    return Scaffold(
      appBar: AppBar(
        title: Text(place.name),
        actions: [
          IconButton(
            onPressed: () {
              ref.read(appControllerProvider.notifier).toggleFavorite(place.id);
            },
            icon: Icon(
              state.favoritePlaceIds.contains(place.id)
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: state.favoritePlaceIds.contains(place.id)
                  ? Colors.redAccent
                  : AppColors.deepBlue,
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => ref
                    .read(appControllerProvider.notifier)
                    .toggleFavorite(place.id),
                child: Text(
                  state.favoritePlaceIds.contains(place.id)
                      ? 'Saved'
                      : 'Save favorite',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () async {
                  if (place.isBookable) {
                    await ref.read(appControllerProvider.notifier).addPlaceToCart(place.id);
                    if (!context.mounted) {
                      return;
                    }
                    context.push('/booking-cart');
                  } else {
                    context.go('/planner');
                  }
                },
                child: Text(place.isBookable ? 'Book now' : 'Plan visit'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          HKeyetnaImage(
            path: place.imageUrl,
            height: 280,
            width: double.infinity,
          ),
          const SizedBox(height: 18),
          Text(
            place.name,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              InfoPill(
                icon: Icons.location_on_rounded,
                label: governorate.name,
              ),
              InfoPill(
                icon: Icons.star_rounded,
                label: place.rating.toStringAsFixed(1),
                backgroundColor: const Color(0xFFFFE9C7),
                foregroundColor: const Color(0xFF9A5B00),
              ),
              InfoPill(
                icon: Icons.payments_rounded,
                label: formatCurrency(place.averagePrice),
                backgroundColor: AppColors.mist,
              ),
              if (place.isLocalPartner)
                const InfoPill(
                  icon: Icons.handshake_rounded,
                  label: 'Local partner',
                  backgroundColor: Color(0xFFE8F4E4),
                  foregroundColor: AppColors.olive,
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(place.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Recommended for',
            subtitle: 'Themes and interests that align best with this place.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: place.themes
                .map(
                  (theme) => InfoPill(
                    icon: iconForTravelTheme(theme),
                    label: theme.label,
                    backgroundColor: colorForTravelTheme(theme).withOpacity(0.14),
                    foregroundColor: colorForTravelTheme(theme),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Practical details',
            subtitle: 'What to expect before you visit or book.',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Category: ${place.category.label}'),
                  const SizedBox(height: 10),
                  Text('Address: ${place.address}'),
                  const SizedBox(height: 10),
                  Text(
                    'Coordinates: ${place.latitude.toStringAsFixed(4)}, ${place.longitude.toStringAsFixed(4)}',
                  ),
                  const SizedBox(height: 10),
                  Text('Opening hours: ${place.openingHours ?? 'Flexible or by reservation'}'),
                  const SizedBox(height: 10),
                  Text('Recommendation score: ${place.recommendationScore.toStringAsFixed(0)} / 100'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Gallery',
            subtitle: 'Replace placeholder assets with your real media whenever ready.',
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: gallery.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) => HKeyetnaImage(
                path: gallery[index],
                height: 100,
                width: 140,
                borderRadius: 18,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: place.tags
                .map((tag) => Chip(label: Text(tag)))
                .toList(),
          ),
        ],
      ),
    );
  }
}
