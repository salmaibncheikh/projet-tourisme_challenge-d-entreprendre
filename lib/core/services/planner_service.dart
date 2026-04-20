import 'dart:math';

import '../models/app_models.dart';

class PlannerService {
  List<Place> recommendPlaces({
    required List<Place> places,
    AppUser? user,
    TravelTheme? forcedTheme,
    List<String>? preferredGovernorateIds,
    int limit = 8,
  }) {
    final filtered = places.where((place) => place.isActive).toList();
    final scored = [...filtered]
      ..sort(
        (left, right) => _scorePlace(
          right,
          user: user,
          forcedTheme: forcedTheme,
          preferredGovernorateIds: preferredGovernorateIds,
        ).compareTo(
          _scorePlace(
            left,
            user: user,
            forcedTheme: forcedTheme,
            preferredGovernorateIds: preferredGovernorateIds,
          ),
        ),
      );

    return scored.take(limit).toList();
  }

  Itinerary generateItinerary({
    required PlannerRequest request,
    required AppUser user,
    required List<Governorate> governorates,
    required List<Place> places,
    required String Function(String prefix) idBuilder,
  }) {
    final candidates = recommendPlaces(
      places: places,
      user: user.copyWith(
        interests: [request.theme],
        preferredGovernorateIds: request.preferredGovernorateIds,
        travelStyle: request.travelStyle,
      ),
      forcedTheme: request.theme,
      preferredGovernorateIds: request.preferredGovernorateIds,
      limit: max(request.totalDays * 4, 8),
    );

    final usedPlaceIds = <String>{};
    final items = <ItineraryStop>[];

    for (var day = 1; day <= request.totalDays; day++) {
      final morning = _nextPlace(
        candidates,
        usedPlaceIds,
        preferred: const [
          PlaceCategory.activity,
          PlaceCategory.nature,
          PlaceCategory.museum,
        ],
      );
      final midday = _nextPlace(
        candidates,
        usedPlaceIds,
        preferred: const [
          PlaceCategory.restaurant,
          PlaceCategory.artisan,
          PlaceCategory.museum,
        ],
      );
      final evening = _nextPlace(
        candidates,
        usedPlaceIds,
        preferred: const [
          PlaceCategory.accommodation,
          PlaceCategory.activity,
          PlaceCategory.transport,
        ],
      );

      final dayPlaces = [morning, midday, evening].whereType<Place>().toList();
      if (dayPlaces.isEmpty) {
        break;
      }

      final slots = [
        ('09:00', '11:30', 'Morning discovery'),
        ('12:30', '14:00', 'Local immersion'),
        ('16:00', '19:00', 'Evening unwind'),
      ];

      for (var index = 0; index < dayPlaces.length; index++) {
        final place = dayPlaces[index];
        final slot = slots[index];
        items.add(
          ItineraryStop(
            id: idBuilder('stop'),
            placeId: place.id,
            dayNumber: day,
            title: place.name,
            itemType: place.category.label,
            estimatedCost: place.averagePrice * request.travelersCount,
            startTime: slot.$1,
            endTime: slot.$2,
            notes:
                '${slot.$3} featuring a ${place.category.label.toLowerCase()} stop with local character.',
          ),
        );
      }
    }

    final selectedPlaces = items
        .map((item) => places.firstWhere((place) => place.id == item.placeId))
        .toList();
    final selectedGovernorateIds = selectedPlaces
        .map((place) => place.governorateId)
        .toSet()
        .toList();
    final selectedGovernorates = governorates
        .where((item) => selectedGovernorateIds.contains(item.id))
        .map((item) => item.name)
        .take(3)
        .toList();

    final totalEstimatedCost =
        items.fold<double>(0, (total, item) => total + item.estimatedCost);
    final localImpactScore = calculateImpactScore(selectedPlaces);
    final regionLabel = selectedGovernorates.isEmpty
        ? 'Tunisia'
        : selectedGovernorates.join(' • ');

    return Itinerary(
      id: idBuilder('itinerary'),
      userId: user.id,
      title: '${request.theme.label} journey in $regionLabel',
      theme: request.theme,
      budget: request.budget,
      startDate: request.startDate,
      endDate: request.endDate,
      travelersCount: request.travelersCount,
      localImpactScore: localImpactScore,
      totalEstimatedCost: totalEstimatedCost,
      items: items,
      placeIds: selectedPlaces.map((item) => item.id).toSet().toList(),
      governorateIds: selectedGovernorateIds,
      summary:
          'A ${request.totalDays}-day ${request.theme.label.toLowerCase()} route blending local partners, practical logistics, and memorable Tunisia moments.',
    );
  }

  double calculateImpactScore(List<Place> places) {
    if (places.isEmpty) {
      return 0;
    }

    final localPartners = places.where((place) => place.isLocalPartner).length;
    final artisans = places.where((place) => place.category == PlaceCategory.artisan).length;
    final familyFriendly = places.where((place) => place.isFamilyFriendly).length;

    final baseScore = (localPartners / places.length) * 60;
    final artisanBonus = min(artisans * 8, 24);
    final familyBonus = min(familyFriendly * 4, 16);
    return (baseScore + artisanBonus + familyBonus).clamp(0, 100).toDouble();
  }

  double _scorePlace(
    Place place, {
    AppUser? user,
    TravelTheme? forcedTheme,
    List<String>? preferredGovernorateIds,
  }) {
    var score = place.recommendationScore * 1.8 + place.rating * 20;

    final activeThemes = <TravelTheme>{
      if (forcedTheme != null) forcedTheme,
      ...?user?.interests,
    };
    if (activeThemes.any(place.matchesTheme)) {
      score += 28;
    }

    final preferredRegions = preferredGovernorateIds ?? user?.preferredGovernorateIds ?? const [];
    if (preferredRegions.contains(place.governorateId)) {
      score += 18;
    }

    final travelStyle = user?.travelStyle;
    if (travelStyle == TravelStyle.family && place.isFamilyFriendly) {
      score += 16;
    }
    if (travelStyle == TravelStyle.solo && place.tags.contains('solo-friendly')) {
      score += 10;
    }
    if (travelStyle == TravelStyle.couple && place.tags.contains('romantic')) {
      score += 10;
    }
    if (travelStyle == TravelStyle.friends && place.tags.contains('group-friendly')) {
      score += 10;
    }
    if (place.isLocalPartner) {
      score += 12;
    }
    return score;
  }

  Place? _nextPlace(
    List<Place> places,
    Set<String> usedPlaceIds, {
    required List<PlaceCategory> preferred,
  }) {
    for (final category in preferred) {
      for (final place in places) {
        if (!usedPlaceIds.contains(place.id) && place.category == category) {
          usedPlaceIds.add(place.id);
          return place;
        }
      }
    }

    for (final place in places) {
      if (!usedPlaceIds.contains(place.id)) {
        usedPlaceIds.add(place.id);
        return place;
      }
    }
    return null;
  }
}
