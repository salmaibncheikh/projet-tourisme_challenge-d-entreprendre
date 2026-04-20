import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/app_models.dart';

class TravelRepository {
  Future<List<Governorate>> loadGovernorates() async {
    final raw = await rootBundle.loadString('assets/data/governorates.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => Governorate.fromJson(
            Map<String, dynamic>.from(item as Map<String, dynamic>),
          ),
        )
        .toList();
  }

  Future<List<Place>> loadPlaces() async {
    final raw = await rootBundle.loadString('assets/data/places.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => Place.fromJson(
            Map<String, dynamic>.from(item as Map<String, dynamic>),
          ),
        )
        .toList();
  }

  Future<List<AppBanner>> loadBanners() async {
    try {
      final raw = await rootBundle.loadString('assets/data/banners.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (item) => AppBanner.fromJson(
              Map<String, dynamic>.from(item as Map<String, dynamic>),
            ),
          )
          .toList();
    } catch (_) {
      return const [
        AppBanner(
          id: 'banner-demo-1',
          title: 'Live Tunisia beyond the postcard',
          subtitle: 'Curated routes, artisan stories, and local stays.',
          imageUrl: 'assets/images/banners/tunisia-curated.jpg',
          ctaLabel: 'Plan my stay',
          theme: TravelTheme.heritage,
        ),
        AppBanner(
          id: 'banner-demo-2',
          title: 'Desert dawns and blue medinas',
          subtitle: 'Balance coastlines, culture, and desert adventure.',
          imageUrl: 'assets/images/banners/tunisia-escape.jpg',
          ctaLabel: 'Explore governorates',
          theme: TravelTheme.adventure,
        ),
      ];
    }
  }
}
