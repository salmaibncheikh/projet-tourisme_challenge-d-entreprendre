import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/env.dart';
import '../models/app_models.dart';

class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  bool _enabled = false;

  bool get isEnabled => _enabled;

  SupabaseClient? get _client => _enabled ? Supabase.instance.client : null;

  Future<void> initialize(EnvConfig envConfig) async {
    if (!envConfig.hasSupabase || _enabled) {
      return;
    }

    try {
      await Supabase.initialize(
        url: envConfig.supabaseUrl,
        anonKey: envConfig.supabaseAnonKey,
      );
      _enabled = true;
    } catch (_) {
      _enabled = false;
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String country,
  }) async {
    final client = _client;
    if (client == null) {
      return null;
    }

    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'country': country,
      },
    );

    return response.user?.id;
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      return null;
    }

    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return response.user?.id;
  }

  Future<void> sendPasswordReset(String email) async {
    final client = _client;
    if (client == null) {
      return;
    }

    await client.auth.resetPasswordForEmail(email);
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) {
      return;
    }

    await client.auth.signOut();
  }

  Future<AppUser?> fetchProfile(String userId) async {
    final client = _client;
    if (client == null) {
      return null;
    }

    final row =
        await client.from('profiles').select().eq('id', userId).maybeSingle();
    if (row == null) {
      return null;
    }

    return AppUser(
      id: row['id'] as String? ?? userId,
      fullName: row['full_name'] as String? ?? 'HKEYETNA Explorer',
      email: row['email'] as String? ?? '',
      country: row['country'] as String? ?? 'Tunisia',
      isGuest: false,
      onboardingCompleted: row['onboarding_completed'] as bool? ?? false,
      interests: (row['preferred_interests'] as List<dynamic>? ?? [])
          .map((item) => TravelThemeX.fromName(item.toString()))
          .toList(),
      preferredGovernorateIds:
          (row['preferred_governorate_ids'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      travelStyle: (row['travel_style'] as String?)?.isNotEmpty == true
          ? TravelStyleX.fromName(row['travel_style'] as String)
          : null,
      createdAt: (row['created_at'] as String?)?.isNotEmpty == true
          ? DateTime.parse(row['created_at'] as String)
          : null,
    );
  }

  Future<void> upsertProfile(AppUser user) async {
    final client = _client;
    if (client == null || user.isGuest) {
      return;
    }

    await client.from('profiles').upsert({
      'id': user.id,
      'email': user.email,
      'full_name': user.fullName,
      'country': user.country,
      'preferred_interests': user.interests.map((item) => item.name).toList(),
      'preferred_governorate_ids': user.preferredGovernorateIds,
      'travel_style': user.travelStyle?.name,
      'onboarding_completed': user.onboardingCompleted,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> syncFavorites({
    required String userId,
    required List<String> placeIds,
  }) async {
    final client = _client;
    if (client == null) {
      return;
    }

    await client.from('favorites').delete().eq('user_id', userId);
    if (placeIds.isEmpty) {
      return;
    }

    await client.from('favorites').insert(
          placeIds
              .map(
                (placeId) => {
                  'user_id': userId,
                  'place_id': placeId,
                },
              )
              .toList(),
        );
  }

  Future<void> saveItinerary(Itinerary itinerary) async {
    final client = _client;
    if (client == null) {
      return;
    }

    await client.from('itineraries').upsert({
      'id': itinerary.id,
      'user_id': itinerary.userId,
      'title': itinerary.title,
      'theme': itinerary.theme.name,
      'budget': itinerary.budget,
      'start_date': itinerary.startDate.toIso8601String(),
      'end_date': itinerary.endDate.toIso8601String(),
      'travelers_count': itinerary.travelersCount,
      'local_impact_score': itinerary.localImpactScore,
      'total_estimated_cost': itinerary.totalEstimatedCost,
      'updated_at': DateTime.now().toIso8601String(),
    });

    await client.from('itinerary_items').delete().eq('itinerary_id', itinerary.id);
    if (itinerary.items.isEmpty) {
      return;
    }

    await client.from('itinerary_items').insert(
          itinerary.items
              .asMap()
              .entries
              .map(
                (entry) => {
                  'id': entry.value.id,
                  'itinerary_id': itinerary.id,
                  'place_id': entry.value.placeId,
                  'day_number': entry.value.dayNumber,
                  'start_time': entry.value.startTime,
                  'end_time': entry.value.endTime,
                  'item_type': entry.value.itemType,
                  'estimated_cost': entry.value.estimatedCost,
                  'notes': entry.value.notes,
                  'sort_order': entry.key,
                },
              )
              .toList(),
        );
  }

  Future<void> saveBooking(Booking booking) async {
    final client = _client;
    if (client == null) {
      return;
    }

    await client.from('bookings').upsert({
      'id': booking.id,
      'user_id': booking.userId,
      'status': booking.status.name,
      'total_amount': booking.totalAmount,
      'currency': booking.currency,
      'payment_status': booking.paymentStatus.name,
      'booked_from_itinerary_id': booking.bookedFromItineraryId,
      'updated_at': DateTime.now().toIso8601String(),
    });

    await client.from('booking_items').delete().eq('booking_id', booking.id);
    if (booking.items.isEmpty) {
      return;
    }

    await client.from('booking_items').insert(
          booking.items
              .map(
                (item) => {
                  'booking_id': booking.id,
                  'place_id': item.placeId,
                  'title': item.title,
                  'item_type': item.type,
                  'quantity': item.quantity,
                  'unit_price': item.unitPrice,
                },
              )
              .toList(),
        );
  }

  Future<void> savePayment(PaymentRecord payment) async {
    final client = _client;
    if (client == null) {
      return;
    }

    await client.from('payments').upsert({
      'id': payment.id,
      'booking_id': payment.bookingId,
      'provider': payment.provider,
      'provider_reference': payment.providerReference,
      'amount': payment.amount,
      'currency': payment.currency,
      'status': payment.status.name,
      'paid_at': payment.paidAt?.toIso8601String(),
      'raw_response': payment.rawResponse,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}
