import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../shared/widgets/common_widgets.dart';

class GovernoratesPage extends ConsumerStatefulWidget {
  const GovernoratesPage({
    super.key,
    this.initialTheme,
  });

  final String? initialTheme;

  @override
  ConsumerState<GovernoratesPage> createState() => _GovernoratesPageState();
}

class _GovernoratesPageState extends ConsumerState<GovernoratesPage> {
  TravelTheme? _selectedTheme;
  String _query = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialTheme != null && widget.initialTheme!.isNotEmpty) {
      _selectedTheme = TravelThemeX.fromName(widget.initialTheme!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final governorateLookup = {
      for (final governorate in state.governorates) governorate.id: governorate.name,
    };

    final filteredPlaces = state.places.where((place) {
      final matchesTheme =
          _selectedTheme == null ? true : place.matchesTheme(_selectedTheme!);
      final text = _query.trim().toLowerCase();
      final matchesText = text.isEmpty ||
          place.name.toLowerCase().contains(text) ||
          place.shortDescription.toLowerCase().contains(text) ||
          governorateLookup[place.governorateId]!.toLowerCase().contains(text);
      return matchesTheme && matchesText;
    }).toList();

    final visibleGovernorates = state.governorates.where((governorate) {
      final text = _query.trim().toLowerCase();
      final matchesGovernorateText = text.isEmpty ||
          governorate.name.toLowerCase().contains(text) ||
          governorate.description.toLowerCase().contains(text);
      final hasPlaceMatch =
          filteredPlaces.any((place) => place.governorateId == governorate.id);
      return matchesGovernorateText || hasPlaceMatch;
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionHeader(
            title: 'Explore Tunisia',
            subtitle:
                'Browse all 24 governorates, then narrow the discovery feed by theme or region.',
          ),
          const SizedBox(height: 18),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search governorates or experiences',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All themes'),
                  selected: _selectedTheme == null,
                  onSelected: (_) => setState(() => _selectedTheme = null),
                ),
                const SizedBox(width: 8),
                ...TravelTheme.values.map(
                  (theme) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _selectedTheme == theme,
                      avatar: Icon(
                        iconForTravelTheme(theme),
                        size: 18,
                        color: _selectedTheme == theme ? Colors.white : null,
                      ),
                      label: Text(theme.label),
                      onSelected: (_) {
                        setState(() {
                          _selectedTheme = _selectedTheme == theme ? null : theme;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Governorates',
            subtitle: '${visibleGovernorates.length} regions available in the starter dataset.',
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleGovernorates.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              mainAxisExtent: 320,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, index) {
              final governorate = visibleGovernorates[index];
              final placeCount = filteredPlaces
                  .where((place) => place.governorateId == governorate.id)
                  .length;
              return GovernorateCard(
                governorate: governorate,
                placeCount: placeCount,
              );
            },
          ),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Matching experiences',
            subtitle: 'Places filtered by your current search and theme.',
          ),
          const SizedBox(height: 14),
          if (filteredPlaces.isEmpty)
            const EmptyStateView(
              title: 'No matches found',
              message:
                  'Try another theme or search term to surface more places from the Tunisia starter library.',
            )
          else
            ...filteredPlaces.take(8).map(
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
      ),
    );
  }
}
