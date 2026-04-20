const Object _sentinel = Object();

enum TravelTheme {
  culinary,
  nature,
  heritage,
  artisan,
  cycling,
  adventure,
}

extension TravelThemeX on TravelTheme {
  String get label => switch (this) {
        TravelTheme.culinary => 'Culinary',
        TravelTheme.nature => 'Nature',
        TravelTheme.heritage => 'Heritage',
        TravelTheme.artisan => 'Artisan',
        TravelTheme.cycling => 'Cycling',
        TravelTheme.adventure => 'Adventure',
      };

  String get description => switch (this) {
        TravelTheme.culinary => 'Markets, tasting trails, and local recipes.',
        TravelTheme.nature => 'Coastal escapes, oases, forests, and lakes.',
        TravelTheme.heritage => 'Museums, medinas, and living culture.',
        TravelTheme.artisan => 'Studios, crafts, workshops, and makers.',
        TravelTheme.cycling => 'Scenic rides, endurance loops, and active stays.',
        TravelTheme.adventure => 'Hiking, desert camps, and adrenaline-filled days.',
      };

  static TravelTheme fromName(String value) {
    return TravelTheme.values.firstWhere(
      (theme) => theme.name == value,
      orElse: () => TravelTheme.culinary,
    );
  }
}

enum PlaceCategory {
  accommodation,
  restaurant,
  artisan,
  activity,
  museum,
  nature,
  transport,
}

extension PlaceCategoryX on PlaceCategory {
  String get label => switch (this) {
        PlaceCategory.accommodation => 'Accommodation',
        PlaceCategory.restaurant => 'Restaurant',
        PlaceCategory.artisan => 'Artisan',
        PlaceCategory.activity => 'Activity',
        PlaceCategory.museum => 'Museum',
        PlaceCategory.nature => 'Nature Spot',
        PlaceCategory.transport => 'Transport',
      };

  bool get isBookable => switch (this) {
        PlaceCategory.accommodation ||
        PlaceCategory.activity ||
        PlaceCategory.transport =>
          true,
        _ => false,
      };

  static PlaceCategory fromName(String value) {
    return PlaceCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => PlaceCategory.activity,
    );
  }
}

enum TravelStyle {
  solo,
  couple,
  family,
  friends,
}

extension TravelStyleX on TravelStyle {
  String get label => switch (this) {
        TravelStyle.solo => 'Solo',
        TravelStyle.couple => 'Couple',
        TravelStyle.family => 'Family',
        TravelStyle.friends => 'Friends',
      };

  static TravelStyle fromName(String value) {
    return TravelStyle.values.firstWhere(
      (style) => style.name == value,
      orElse: () => TravelStyle.solo,
    );
  }
}

enum BookingStatus {
  draft,
  pendingPayment,
  confirmed,
  cancelled,
}

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
        BookingStatus.draft => 'Draft',
        BookingStatus.pendingPayment => 'Pending payment',
        BookingStatus.confirmed => 'Confirmed',
        BookingStatus.cancelled => 'Cancelled',
      };

  static BookingStatus fromName(String value) {
    return BookingStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => BookingStatus.draft,
    );
  }
}

enum PaymentStatus {
  pending,
  success,
  failed,
  refunded,
}

extension PaymentStatusX on PaymentStatus {
  String get label => switch (this) {
        PaymentStatus.pending => 'Pending',
        PaymentStatus.success => 'Success',
        PaymentStatus.failed => 'Failed',
        PaymentStatus.refunded => 'Refunded',
      };

  static PaymentStatus fromName(String value) {
    return PaymentStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

class Governorate {
  const Governorate({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.heroImage,
    required this.coverImage,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String slug;
  final String name;
  final String description;
  final String heroImage;
  final String coverImage;
  final double latitude;
  final double longitude;

  factory Governorate.fromJson(Map<String, dynamic> json) {
    return Governorate(
      id: json['id'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      heroImage: json['hero_image'] as String? ?? '',
      coverImage: json['cover_image'] as String? ?? '',
      latitude: (json['latitude'] as num? ?? 0).toDouble(),
      longitude: (json['longitude'] as num? ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'name': name,
      'description': description,
      'hero_image': heroImage,
      'cover_image': coverImage,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class Place {
  const Place({
    required this.id,
    required this.governorateId,
    required this.category,
    required this.name,
    required this.description,
    required this.shortDescription,
    required this.imageUrl,
    required this.galleryUrls,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.priceMin,
    required this.priceMax,
    required this.rating,
    required this.recommendationScore,
    required this.isFamilyFriendly,
    required this.isLocalPartner,
    required this.isActive,
    required this.tags,
    required this.themes,
    this.openingHours,
    this.estimatedDurationMinutes,
  });

  final String id;
  final String governorateId;
  final PlaceCategory category;
  final String name;
  final String description;
  final String shortDescription;
  final String imageUrl;
  final List<String> galleryUrls;
  final String address;
  final double latitude;
  final double longitude;
  final double priceMin;
  final double priceMax;
  final double rating;
  final double recommendationScore;
  final bool isFamilyFriendly;
  final bool isLocalPartner;
  final bool isActive;
  final List<String> tags;
  final List<TravelTheme> themes;
  final String? openingHours;
  final int? estimatedDurationMinutes;

  double get averagePrice => (priceMin + priceMax) / 2;

  bool get isBookable => category.isBookable;

  bool matchesTheme(TravelTheme theme) => themes.contains(theme);

  factory Place.fromJson(Map<String, dynamic> json) {
    final rawGallery = (json['gallery_urls'] as List<dynamic>? ?? [])
        .map((item) => item.toString())
        .toList();
    final rawThemes = (json['themes'] as List<dynamic>? ?? [])
        .map((item) => TravelThemeX.fromName(item.toString()))
        .toList();
    final rawTags = (json['tags'] as List<dynamic>? ?? [])
        .map((item) => item.toString())
        .toList();

    return Place(
      id: json['id'] as String? ?? '',
      governorateId: json['governorate_id'] as String? ?? '',
      category: PlaceCategoryX.fromName(json['category'] as String? ?? ''),
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      shortDescription: json['short_description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      galleryUrls: rawGallery,
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num? ?? 0).toDouble(),
      longitude: (json['longitude'] as num? ?? 0).toDouble(),
      priceMin: (json['price_min'] as num? ?? 0).toDouble(),
      priceMax: (json['price_max'] as num? ?? 0).toDouble(),
      rating: (json['rating'] as num? ?? 0).toDouble(),
      recommendationScore:
          (json['recommendation_score'] as num? ?? 0).toDouble(),
      isFamilyFriendly: json['is_family_friendly'] as bool? ?? false,
      isLocalPartner: json['is_local_partner'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      tags: rawTags,
      themes: rawThemes,
      openingHours: json['opening_hours'] as String?,
      estimatedDurationMinutes:
          (json['estimated_duration_minutes'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'governorate_id': governorateId,
      'category': category.name,
      'name': name,
      'description': description,
      'short_description': shortDescription,
      'image_url': imageUrl,
      'gallery_urls': galleryUrls,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'price_min': priceMin,
      'price_max': priceMax,
      'rating': rating,
      'recommendation_score': recommendationScore,
      'is_family_friendly': isFamilyFriendly,
      'is_local_partner': isLocalPartner,
      'is_active': isActive,
      'tags': tags,
      'themes': themes.map((item) => item.name).toList(),
      'opening_hours': openingHours,
      'estimated_duration_minutes': estimatedDurationMinutes,
    };
  }
}

class AppBanner {
  const AppBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.ctaLabel,
    required this.theme,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String ctaLabel;
  final TravelTheme theme;

  factory AppBanner.fromJson(Map<String, dynamic> json) {
    return AppBanner(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      ctaLabel: json['cta_label'] as String? ?? '',
      theme: TravelThemeX.fromName(json['theme'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
      'cta_label': ctaLabel,
      'theme': theme.name,
    };
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.country,
    required this.isGuest,
    required this.onboardingCompleted,
    required this.interests,
    required this.preferredGovernorateIds,
    this.travelStyle,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String country;
  final bool isGuest;
  final bool onboardingCompleted;
  final List<TravelTheme> interests;
  final List<String> preferredGovernorateIds;
  final TravelStyle? travelStyle;
  final DateTime? createdAt;

  String get initials {
    final parts = fullName.trim().split(' ');
    final seed = parts.where((part) => part.isNotEmpty).take(2).toList();
    if (seed.isEmpty) {
      return 'HK';
    }
    return seed.map((item) => item[0].toUpperCase()).join();
  }

  AppUser copyWith({
    String? id,
    String? fullName,
    String? email,
    String? country,
    bool? isGuest,
    bool? onboardingCompleted,
    List<TravelTheme>? interests,
    List<String>? preferredGovernorateIds,
    Object? travelStyle = _sentinel,
    Object? createdAt = _sentinel,
  }) {
    return AppUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      country: country ?? this.country,
      isGuest: isGuest ?? this.isGuest,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      interests: interests ?? this.interests,
      preferredGovernorateIds:
          preferredGovernorateIds ?? this.preferredGovernorateIds,
      travelStyle: travelStyle == _sentinel
          ? this.travelStyle
          : travelStyle as TravelStyle?,
      createdAt: createdAt == _sentinel
          ? this.createdAt
          : createdAt as DateTime?,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      country: json['country'] as String? ?? '',
      isGuest: json['is_guest'] as bool? ?? false,
      onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
      interests: (json['interests'] as List<dynamic>? ?? [])
          .map((item) => TravelThemeX.fromName(item.toString()))
          .toList(),
      preferredGovernorateIds:
          (json['preferred_governorate_ids'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      travelStyle: (json['travel_style'] as String?)?.isNotEmpty == true
          ? TravelStyleX.fromName(json['travel_style'] as String)
          : null,
      createdAt: (json['created_at'] as String?)?.isNotEmpty == true
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'country': country,
      'is_guest': isGuest,
      'onboarding_completed': onboardingCompleted,
      'interests': interests.map((item) => item.name).toList(),
      'preferred_governorate_ids': preferredGovernorateIds,
      'travel_style': travelStyle?.name,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class LocalAuthAccount {
  const LocalAuthAccount({
    required this.user,
    required this.password,
  });

  final AppUser user;
  final String password;

  factory LocalAuthAccount.fromJson(Map<String, dynamic> json) {
    return LocalAuthAccount(
      user: AppUser.fromJson(
        Map<String, dynamic>.from(json['user'] as Map<dynamic, dynamic>? ?? {}),
      ),
      password: json['password'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'password': password,
    };
  }
}

class PlannerRequest {
  const PlannerRequest({
    required this.startDate,
    required this.endDate,
    required this.travelersCount,
    required this.budget,
    required this.travelStyle,
    required this.theme,
    required this.preferredGovernorateIds,
    required this.activityLevel,
  });

  final DateTime startDate;
  final DateTime endDate;
  final int travelersCount;
  final double budget;
  final TravelStyle travelStyle;
  final TravelTheme theme;
  final List<String> preferredGovernorateIds;
  final int activityLevel;

  int get totalDays => endDate.difference(startDate).inDays + 1;
}

class ItineraryStop {
  const ItineraryStop({
    required this.id,
    required this.placeId,
    required this.dayNumber,
    required this.title,
    required this.itemType,
    required this.estimatedCost,
    required this.startTime,
    required this.endTime,
    required this.notes,
  });

  final String id;
  final String placeId;
  final int dayNumber;
  final String title;
  final String itemType;
  final double estimatedCost;
  final String startTime;
  final String endTime;
  final String notes;

  factory ItineraryStop.fromJson(Map<String, dynamic> json) {
    return ItineraryStop(
      id: json['id'] as String? ?? '',
      placeId: json['place_id'] as String? ?? '',
      dayNumber: (json['day_number'] as num? ?? 1).toInt(),
      title: json['title'] as String? ?? '',
      itemType: json['item_type'] as String? ?? '',
      estimatedCost: (json['estimated_cost'] as num? ?? 0).toDouble(),
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'place_id': placeId,
      'day_number': dayNumber,
      'title': title,
      'item_type': itemType,
      'estimated_cost': estimatedCost,
      'start_time': startTime,
      'end_time': endTime,
      'notes': notes,
    };
  }
}

class Itinerary {
  const Itinerary({
    required this.id,
    required this.userId,
    required this.title,
    required this.theme,
    required this.budget,
    required this.startDate,
    required this.endDate,
    required this.travelersCount,
    required this.localImpactScore,
    required this.totalEstimatedCost,
    required this.items,
    required this.placeIds,
    required this.governorateIds,
    required this.summary,
  });

  final String id;
  final String userId;
  final String title;
  final TravelTheme theme;
  final double budget;
  final DateTime startDate;
  final DateTime endDate;
  final int travelersCount;
  final double localImpactScore;
  final double totalEstimatedCost;
  final List<ItineraryStop> items;
  final List<String> placeIds;
  final List<String> governorateIds;
  final String summary;

  int get totalDays => endDate.difference(startDate).inDays + 1;

  Itinerary copyWith({
    String? id,
    String? userId,
    String? title,
    TravelTheme? theme,
    double? budget,
    DateTime? startDate,
    DateTime? endDate,
    int? travelersCount,
    double? localImpactScore,
    double? totalEstimatedCost,
    List<ItineraryStop>? items,
    List<String>? placeIds,
    List<String>? governorateIds,
    String? summary,
  }) {
    return Itinerary(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      theme: theme ?? this.theme,
      budget: budget ?? this.budget,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      travelersCount: travelersCount ?? this.travelersCount,
      localImpactScore: localImpactScore ?? this.localImpactScore,
      totalEstimatedCost: totalEstimatedCost ?? this.totalEstimatedCost,
      items: items ?? this.items,
      placeIds: placeIds ?? this.placeIds,
      governorateIds: governorateIds ?? this.governorateIds,
      summary: summary ?? this.summary,
    );
  }

  factory Itinerary.fromJson(Map<String, dynamic> json) {
    return Itinerary(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      theme: TravelThemeX.fromName(json['theme'] as String? ?? ''),
      budget: (json['budget'] as num? ?? 0).toDouble(),
      startDate: DateTime.parse(
        json['start_date'] as String? ?? DateTime.now().toIso8601String(),
      ),
      endDate: DateTime.parse(
        json['end_date'] as String? ?? DateTime.now().toIso8601String(),
      ),
      travelersCount: (json['travelers_count'] as num? ?? 1).toInt(),
      localImpactScore:
          (json['local_impact_score'] as num? ?? 0).toDouble(),
      totalEstimatedCost:
          (json['total_estimated_cost'] as num? ?? 0).toDouble(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (item) => ItineraryStop.fromJson(
              Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
            ),
          )
          .toList(),
      placeIds: (json['place_ids'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      governorateIds: (json['governorate_ids'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      summary: json['summary'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'theme': theme.name,
      'budget': budget,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'travelers_count': travelersCount,
      'local_impact_score': localImpactScore,
      'total_estimated_cost': totalEstimatedCost,
      'items': items.map((item) => item.toJson()).toList(),
      'place_ids': placeIds,
      'governorate_ids': governorateIds,
      'summary': summary,
    };
  }
}

class BookingItem {
  const BookingItem({
    required this.placeId,
    required this.title,
    required this.type,
    required this.quantity,
    required this.unitPrice,
  });

  final String placeId;
  final String title;
  final String type;
  final int quantity;
  final double unitPrice;

  double get totalPrice => quantity * unitPrice;

  factory BookingItem.fromJson(Map<String, dynamic> json) {
    return BookingItem(
      placeId: json['place_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? '',
      quantity: (json['quantity'] as num? ?? 1).toInt(),
      unitPrice: (json['unit_price'] as num? ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'place_id': placeId,
      'title': title,
      'type': type,
      'quantity': quantity,
      'unit_price': unitPrice,
    };
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.status,
    required this.totalAmount,
    required this.currency,
    required this.paymentStatus,
    required this.bookedFromItineraryId,
    required this.items,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final BookingStatus status;
  final double totalAmount;
  final String currency;
  final PaymentStatus paymentStatus;
  final String? bookedFromItineraryId;
  final List<BookingItem> items;
  final DateTime createdAt;

  Booking copyWith({
    String? id,
    String? userId,
    BookingStatus? status,
    double? totalAmount,
    String? currency,
    PaymentStatus? paymentStatus,
    Object? bookedFromItineraryId = _sentinel,
    List<BookingItem>? items,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      currency: currency ?? this.currency,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      bookedFromItineraryId: bookedFromItineraryId == _sentinel
          ? this.bookedFromItineraryId
          : bookedFromItineraryId as String?,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      status: BookingStatusX.fromName(json['status'] as String? ?? ''),
      totalAmount: (json['total_amount'] as num? ?? 0).toDouble(),
      currency: json['currency'] as String? ?? 'TND',
      paymentStatus:
          PaymentStatusX.fromName(json['payment_status'] as String? ?? ''),
      bookedFromItineraryId: json['booked_from_itinerary_id'] as String?,
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (item) => BookingItem.fromJson(
              Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
            ),
          )
          .toList(),
      createdAt: DateTime.parse(
        json['created_at'] as String? ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'status': status.name,
      'total_amount': totalAmount,
      'currency': currency,
      'payment_status': paymentStatus.name,
      'booked_from_itinerary_id': bookedFromItineraryId,
      'items': items.map((item) => item.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.bookingId,
    required this.provider,
    required this.providerReference,
    required this.amount,
    required this.currency,
    required this.status,
    this.paidAt,
    this.rawResponse = const {},
  });

  final String id;
  final String bookingId;
  final String provider;
  final String providerReference;
  final double amount;
  final String currency;
  final PaymentStatus status;
  final DateTime? paidAt;
  final Map<String, dynamic> rawResponse;

  PaymentRecord copyWith({
    String? id,
    String? bookingId,
    String? provider,
    String? providerReference,
    double? amount,
    String? currency,
    PaymentStatus? status,
    Object? paidAt = _sentinel,
    Map<String, dynamic>? rawResponse,
  }) {
    return PaymentRecord(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      provider: provider ?? this.provider,
      providerReference: providerReference ?? this.providerReference,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      paidAt: paidAt == _sentinel ? this.paidAt : paidAt as DateTime?,
      rawResponse: rawResponse ?? this.rawResponse,
    );
  }

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: json['id'] as String? ?? '',
      bookingId: json['booking_id'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      providerReference: json['provider_reference'] as String? ?? '',
      amount: (json['amount'] as num? ?? 0).toDouble(),
      currency: json['currency'] as String? ?? 'TND',
      status: PaymentStatusX.fromName(json['status'] as String? ?? ''),
      paidAt: (json['paid_at'] as String?)?.isNotEmpty == true
          ? DateTime.parse(json['paid_at'] as String)
          : null,
      rawResponse:
          Map<String, dynamic>.from(json['raw_response'] as Map? ?? const {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'booking_id': bookingId,
      'provider': provider,
      'provider_reference': providerReference,
      'amount': amount,
      'currency': currency,
      'status': status.name,
      'paid_at': paidAt?.toIso8601String(),
      'raw_response': rawResponse,
    };
  }
}

class AppState {
  const AppState({
    required this.initialized,
    required this.isLoading,
    required this.governorates,
    required this.places,
    required this.banners,
    required this.favoritePlaceIds,
    required this.cartPlaceIds,
    required this.currentUser,
    required this.itineraries,
    required this.bookings,
    required this.payments,
    required this.selectedItineraryId,
    required this.searchQuery,
    required this.errorMessage,
  });

  factory AppState.initial() {
    return const AppState(
      initialized: false,
      isLoading: true,
      governorates: [],
      places: [],
      banners: [],
      favoritePlaceIds: [],
      cartPlaceIds: [],
      currentUser: null,
      itineraries: [],
      bookings: [],
      payments: [],
      selectedItineraryId: null,
      searchQuery: '',
      errorMessage: null,
    );
  }

  final bool initialized;
  final bool isLoading;
  final List<Governorate> governorates;
  final List<Place> places;
  final List<AppBanner> banners;
  final List<String> favoritePlaceIds;
  final List<String> cartPlaceIds;
  final AppUser? currentUser;
  final List<Itinerary> itineraries;
  final List<Booking> bookings;
  final List<PaymentRecord> payments;
  final String? selectedItineraryId;
  final String searchQuery;
  final String? errorMessage;

  AppState copyWith({
    bool? initialized,
    bool? isLoading,
    List<Governorate>? governorates,
    List<Place>? places,
    List<AppBanner>? banners,
    List<String>? favoritePlaceIds,
    List<String>? cartPlaceIds,
    Object? currentUser = _sentinel,
    List<Itinerary>? itineraries,
    List<Booking>? bookings,
    List<PaymentRecord>? payments,
    Object? selectedItineraryId = _sentinel,
    String? searchQuery,
    Object? errorMessage = _sentinel,
  }) {
    return AppState(
      initialized: initialized ?? this.initialized,
      isLoading: isLoading ?? this.isLoading,
      governorates: governorates ?? this.governorates,
      places: places ?? this.places,
      banners: banners ?? this.banners,
      favoritePlaceIds: favoritePlaceIds ?? this.favoritePlaceIds,
      cartPlaceIds: cartPlaceIds ?? this.cartPlaceIds,
      currentUser:
          currentUser == _sentinel ? this.currentUser : currentUser as AppUser?,
      itineraries: itineraries ?? this.itineraries,
      bookings: bookings ?? this.bookings,
      payments: payments ?? this.payments,
      selectedItineraryId: selectedItineraryId == _sentinel
          ? this.selectedItineraryId
          : selectedItineraryId as String?,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage == _sentinel
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}
