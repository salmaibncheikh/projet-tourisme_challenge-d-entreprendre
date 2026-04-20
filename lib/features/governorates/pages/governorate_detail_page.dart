import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../shared/widgets/common_widgets.dart';

class GovernorateDetailPage extends ConsumerWidget {
  const GovernorateDetailPage({
    super.key,
    required this.slug,
  });

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final governorate = state.governorates.cast<Governorate?>().firstWhere(
          (item) => item?.slug == slug,
          orElse: () => null,
        );

    if (governorate == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Governorate')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: EmptyStateView(
            title: 'Governorate not found',
            message: 'The requested region could not be loaded.',
          ),
        ),
      );
    }

    final places = state.places
        .where((place) => place.governorateId == governorate.id)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(governorate.name)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HKeyetnaImage(
                    path: governorate.heroImage,
                    height: 240,
                    width: double.infinity,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    governorate.name,
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    governorate.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      InfoPill(
                        icon: Icons.place_rounded,
                        label: '${places.length} places',
                      ),
                      InfoPill(
                        icon: Icons.map_rounded,
                        label:
                            '${governorate.latitude.toStringAsFixed(2)}, ${governorate.longitude.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...[
            PlaceCategory.accommodation,
            PlaceCategory.restaurant,
            PlaceCategory.artisan,
            PlaceCategory.museum,
            PlaceCategory.nature,
            PlaceCategory.activity,
            PlaceCategory.transport,
          ].map(
            (category) => _CategorySection(
              title: category.label,
              places: places.where((place) => place.category == category).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends ConsumerWidget {
  const _CategorySection({
    required this.title,
    required this.places,
  });

  final String title;
  final List<Place> places;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (places.isEmpty) {
      return const SizedBox.shrink();
    }

    final state = ref.watch(appControllerProvider);

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: title,
            subtitle: 'Curated starter content for this governorate.',
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 356,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: places.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final place = places[index];
                return SizedBox(
                  width: 310,
                  child: PlaceCard(
                    place: place,
                    governorateName:
                        state.governorates.firstWhere((item) => item.id == place.governorateId).name,
                    isFavorite: state.favoritePlaceIds.contains(place.id),
                    onFavoriteToggle: () {
                      ref.read(appControllerProvider.notifier).toggleFavorite(place.id);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
