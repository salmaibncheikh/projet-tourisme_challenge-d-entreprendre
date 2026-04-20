import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_controller.dart';
import '../../../shared/widgets/common_widgets.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final favorites = state.places
        .where((place) => state.favoritePlaceIds.contains(place.id))
        .toList();
    final governorateLookup = {
      for (final governorate in state.governorates) governorate.id: governorate.name,
    };

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionHeader(
            title: 'Favorites',
            subtitle: 'Keep the places you want to revisit, compare, or book later.',
          ),
          const SizedBox(height: 18),
          if (favorites.isEmpty)
            EmptyStateView(
              title: 'Nothing saved yet',
              message:
                  'Save destinations, artisans, activities, and stays to build your shortlist.',
              actionLabel: 'Explore Tunisia',
              onAction: () => context.go('/explore'),
            )
          else
            ...favorites.map(
              (place) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: PlaceCard(
                  place: place,
                  governorateName: governorateLookup[place.governorateId] ?? 'Tunisia',
                  isFavorite: true,
                  onFavoriteToggle: () {
                    ref.read(appControllerProvider.notifier).toggleFavorite(place.id);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
