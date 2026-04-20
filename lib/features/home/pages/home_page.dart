import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final plannerService = ref.watch(plannerServiceProvider);

    if (state.isLoading && state.places.isEmpty) {
      return const SafeArea(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final governorateLookup = {
      for (final governorate in state.governorates) governorate.id: governorate.name,
    };
    final query = state.searchQuery.trim().toLowerCase();
    final searchResults = query.isEmpty
        ? const <Place>[]
        : state.places.where((place) {
            return place.name.toLowerCase().contains(query) ||
                place.shortDescription.toLowerCase().contains(query) ||
                place.tags.any((tag) => tag.toLowerCase().contains(query));
          }).take(6).toList();
    final recommended = plannerService.recommendPlaces(
      places: state.places,
      user: state.currentUser,
      limit: 6,
    );
    final featuredGovernorates = state.governorates.take(6).toList();
    final artisans = state.places
        .where((place) => place.category == PlaceCategory.artisan)
        .take(4)
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Welcome to HKEYETNA',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontSize: 30,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Discover Tunisia through local partners, handpicked routes, and a travel plan that adapts to your interests.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 18),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search stays, artisans, restaurants, or regions',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: ref.read(appControllerProvider.notifier).updateSearchQuery,
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 240,
            child: PageView.builder(
              itemCount: state.banners.length,
              itemBuilder: (context, index) {
                final banner = state.banners[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _HomeBannerCard(banner: banner),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Travel themes',
            subtitle: 'Jump into a mood and explore Tunisia through that lens.',
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: TravelTheme.values
                  .map(
                    (theme) => Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ActionChip(
                        avatar: Icon(
                          iconForTravelTheme(theme),
                          size: 18,
                          color: colorForTravelTheme(theme),
                        ),
                        label: Text(theme.label),
                        onPressed: () => context.go('/explore?theme=${theme.name}'),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          if (searchResults.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Search results',
              subtitle: 'Quick matches from the bundled Tunisia starter content.',
            ),
            const SizedBox(height: 14),
            ...searchResults.map(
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
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Featured governorates',
            subtitle: 'All 24 governorates are ready with structured starter content.',
            actionLabel: 'See all',
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 320,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: featuredGovernorates.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final governorate = featuredGovernorates[index];
                final placeCount = state.places
                    .where((place) => place.governorateId == governorate.id)
                    .length;
                return SizedBox(
                  width: 290,
                  child: GovernorateCard(
                    governorate: governorate,
                    placeCount: placeCount,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Recommended experiences',
            subtitle: state.currentUser?.interests.isNotEmpty == true
                ? 'Tailored using your saved interests and travel profile.'
                : 'Popular picks across the Tunisia starter dataset.',
          ),
          const SizedBox(height: 14),
          ...recommended.take(3).map(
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
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Artisans spotlight',
            subtitle: 'Meet makers, workshops, and craft-led experiences.',
          ),
          const SizedBox(height: 14),
          ...artisans.map(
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
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ready to design your stay?',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          color: AppColors.mediterraneanBlue,
                          fontSize: 28,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Build a day-by-day itinerary, estimate your budget, and highlight how much of your spend supports local Tunisia.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => context.go('/planner'),
                    child: const Text('Create my itinerary'),
                  ),
                  if (state.itineraries.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Latest itinerary: ${state.itineraries.first.title}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${formatShortDate(state.itineraries.first.startDate)} - ${formatShortDate(state.itineraries.first.endDate)}',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeBannerCard extends StatelessWidget {
  const _HomeBannerCard({required this.banner});

  final AppBanner banner;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Stack(
        children: [
          Positioned.fill(
            child: HKeyetnaImage(
              path: banner.imageUrl,
              borderRadius: 24,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.05),
                    AppColors.deepBlue.withOpacity(0.72),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoPill(
                  icon: iconForTravelTheme(banner.theme),
                  label: banner.theme.label,
                  backgroundColor: Colors.white.withOpacity(0.92),
                  foregroundColor: colorForTravelTheme(banner.theme),
                ),
                const Spacer(),
                Text(
                  banner.title,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 30,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  banner.subtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withOpacity(0.92),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
