import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_models.dart';
import '../services/local_storage_service.dart';
import '../services/payment_gateway.dart';
import '../services/planner_service.dart';
import '../services/supabase_service.dart';
import '../services/travel_repository.dart';

final localStorageServiceProvider = Provider<LocalStorageService>(
  (ref) => LocalStorageService(),
);

final travelRepositoryProvider = Provider<TravelRepository>(
  (ref) => TravelRepository(),
);

final plannerServiceProvider = Provider<PlannerService>(
  (ref) => PlannerService(),
);

final paymentGatewayProvider = Provider<PaymentGateway>(
  (ref) => MockPaymentGateway(),
);

final supabaseServiceProvider = Provider<SupabaseService>(
  (ref) => SupabaseService.instance,
);

final appControllerProvider =
    StateNotifierProvider<AppController, AppState>((ref) {
  final controller = AppController(
    storage: ref.watch(localStorageServiceProvider),
    repository: ref.watch(travelRepositoryProvider),
    plannerService: ref.watch(plannerServiceProvider),
    paymentGateway: ref.watch(paymentGatewayProvider),
    supabaseService: ref.watch(supabaseServiceProvider),
  );

  unawaited(controller.initialize());
  return controller;
});

class AppController extends StateNotifier<AppState> {
  AppController({
    required LocalStorageService storage,
    required TravelRepository repository,
    required PlannerService plannerService,
    required PaymentGateway paymentGateway,
    required SupabaseService supabaseService,
  })  : _storage = storage,
        _repository = repository,
        _plannerService = plannerService,
        _paymentGateway = paymentGateway,
        _supabaseService = supabaseService,
        super(AppState.initial());

  final LocalStorageService _storage;
  final TravelRepository _repository;
  final PlannerService _plannerService;
  final PaymentGateway _paymentGateway;
  final SupabaseService _supabaseService;
  final Random _random = Random();

  Future<void> initialize() async {
    if (state.initialized && !state.isLoading) {
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final governorates = await _repository.loadGovernorates();
      final places = await _repository.loadPlaces();
      final banners = await _repository.loadBanners();
      final currentUser = await _storage.loadCurrentUser();
      final favorites = await _storage.loadFavoritePlaceIds();
      final cart = await _storage.loadCartPlaceIds();
      final itineraries = await _storage.loadItineraries();
      final bookings = await _storage.loadBookings();
      final payments = await _storage.loadPayments();

      state = state.copyWith(
        initialized: true,
        isLoading: false,
        governorates: governorates,
        places: places,
        banners: banners,
        currentUser: currentUser,
        favoritePlaceIds: favorites,
        cartPlaceIds: cart,
        itineraries: itineraries,
        bookings: bookings,
        payments: payments,
        errorMessage: null,
      );
    } catch (error) {
      state = state.copyWith(
        initialized: true,
        isLoading: false,
        errorMessage: 'Unable to load starter data. $error',
      );
    }
  }

  Future<AppUser> signUp({
    required String fullName,
    required String email,
    required String password,
    required String country,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await _storage.findAccountByEmail(normalizedEmail);
    if (existing != null) {
      throw Exception('An account with this email already exists.');
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      var userId = _buildId('user');
      final remoteUserId = await _supabaseService.signUp(
        email: normalizedEmail,
        password: password,
        fullName: fullName.trim(),
        country: country.trim(),
      );
      if (remoteUserId != null && remoteUserId.isNotEmpty) {
        userId = remoteUserId;
      }

      final user = AppUser(
        id: userId,
        fullName: fullName.trim(),
        email: normalizedEmail,
        country: country.trim(),
        isGuest: false,
        onboardingCompleted: false,
        interests: const [],
        preferredGovernorateIds: const [],
        createdAt: DateTime.now(),
      );

      await _storage.upsertAccount(
        LocalAuthAccount(user: user, password: password),
      );
      await _storage.saveCurrentUser(user);
      await _supabaseService.upsertProfile(user);

      state = state.copyWith(
        isLoading: false,
        currentUser: user,
        errorMessage: null,
      );
      return user;
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      AppUser? user;

      try {
        final remoteId = await _supabaseService.signIn(
          email: normalizedEmail,
          password: password,
        );
        if (remoteId != null) {
          user = await _supabaseService.fetchProfile(remoteId);
        }
      } catch (_) {
        // Local demo auth remains available even if Supabase is not configured.
      }

      final localAccount = await _storage.findAccountByEmail(normalizedEmail);
      if (user == null) {
        if (localAccount == null) {
          throw Exception('No account found for this email.');
        }
        if (localAccount.password != password) {
          throw Exception('Incorrect password.');
        }
        user = localAccount.user;
      }

      await _storage.saveCurrentUser(user);
      state = state.copyWith(
        isLoading: false,
        currentUser: user,
        errorMessage: null,
      );
      return user;
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_supabaseService.isEnabled) {
      throw Exception(
        'Password reset emails are available once Supabase is configured.',
      );
    }
    await _supabaseService.sendPasswordReset(normalizedEmail);
  }

  Future<AppUser> continueAsGuest() async {
    final guestUser = AppUser(
      id: _buildId('guest'),
      fullName: 'Guest Traveler',
      email: 'guest@hkeyetna.app',
      country: 'Tunisia',
      isGuest: true,
      onboardingCompleted: true,
      interests: const [],
      preferredGovernorateIds: const [],
      createdAt: DateTime.now(),
    );

    await _storage.saveCurrentUser(guestUser);
    state = state.copyWith(currentUser: guestUser, errorMessage: null);
    return guestUser;
  }

  Future<AppUser> completeVisitorProfile({
    required List<TravelTheme> interests,
    required TravelStyle travelStyle,
    required List<String> preferredGovernorateIds,
  }) async {
    final currentUser = state.currentUser;
    if (currentUser == null) {
      throw Exception('Create an account before completing your profile.');
    }

    final updatedUser = currentUser.copyWith(
      interests: interests,
      preferredGovernorateIds: preferredGovernorateIds,
      travelStyle: travelStyle,
      onboardingCompleted: true,
    );

    await _storage.saveCurrentUser(updatedUser);
    if (!updatedUser.isGuest) {
      final account = await _storage.findAccountByEmail(updatedUser.email);
      if (account != null) {
        await _storage.upsertAccount(
          LocalAuthAccount(user: updatedUser, password: account.password),
        );
      }
      await _supabaseService.upsertProfile(updatedUser);
    }

    state = state.copyWith(currentUser: updatedUser, errorMessage: null);
    return updatedUser;
  }

  Future<void> toggleFavorite(String placeId) async {
    final favorites = [...state.favoritePlaceIds];
    if (favorites.contains(placeId)) {
      favorites.remove(placeId);
    } else {
      favorites.add(placeId);
    }

    await _storage.saveFavoritePlaceIds(favorites);
    final user = state.currentUser;
    if (user != null && !user.isGuest) {
      await _supabaseService.syncFavorites(userId: user.id, placeIds: favorites);
    }
    state = state.copyWith(favoritePlaceIds: favorites);
  }

  Future<void> addPlaceToCart(String placeId) async {
    if (state.cartPlaceIds.contains(placeId)) {
      return;
    }
    final cart = [...state.cartPlaceIds, placeId];
    await _storage.saveCartPlaceIds(cart);
    state = state.copyWith(cartPlaceIds: cart);
  }

  Future<void> removePlaceFromCart(String placeId) async {
    final cart = [...state.cartPlaceIds]..remove(placeId);
    await _storage.saveCartPlaceIds(cart);
    state = state.copyWith(cartPlaceIds: cart);
  }

  Future<void> clearCart() async {
    await _storage.saveCartPlaceIds(const []);
    state = state.copyWith(cartPlaceIds: const []);
  }

  void updateSearchQuery(String value) {
    state = state.copyWith(searchQuery: value);
  }

  void selectItinerary(String? itineraryId) {
    state = state.copyWith(selectedItineraryId: itineraryId);
  }

  Future<Itinerary> createItinerary(PlannerRequest request) async {
    var user = state.currentUser;
    if (user == null) {
      user = await continueAsGuest();
    }

    final itinerary = _plannerService.generateItinerary(
      request: request,
      user: user,
      governorates: state.governorates,
      places: state.places,
      idBuilder: _buildId,
    );

    final itineraries = [itinerary, ...state.itineraries];
    await _storage.saveItineraries(itineraries);
    await _supabaseService.saveItinerary(itinerary);

    state = state.copyWith(
      itineraries: itineraries,
      selectedItineraryId: itinerary.id,
      errorMessage: null,
    );
    return itinerary;
  }

  Future<Booking> createBooking({
    String? itineraryId,
    List<String>? explicitPlaceIds,
  }) async {
    final user = state.currentUser;
    if (user == null) {
      throw Exception('Sign in or continue as guest before booking.');
    }

    final sourceIds = explicitPlaceIds ??
        (itineraryId != null
            ? state.itineraries
                .firstWhere((item) => item.id == itineraryId)
                .placeIds
            : state.cartPlaceIds);

    final selectedPlaces = state.places
        .where((place) => sourceIds.contains(place.id) && place.isBookable)
        .toList();

    if (selectedPlaces.isEmpty) {
      throw Exception(
        'Add an accommodation, activity, or transport option before booking.',
      );
    }

    final bookingItems = selectedPlaces
        .map(
          (place) => BookingItem(
            placeId: place.id,
            title: place.name,
            type: place.category.label,
            quantity: 1,
            unitPrice: place.averagePrice,
          ),
        )
        .toList();

    final total = bookingItems.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );

    final booking = Booking(
      id: _buildId('booking'),
      userId: user.id,
      status: BookingStatus.pendingPayment,
      totalAmount: total,
      currency: 'TND',
      paymentStatus: PaymentStatus.pending,
      bookedFromItineraryId: itineraryId,
      items: bookingItems,
      createdAt: DateTime.now(),
    );

    final bookings = [booking, ...state.bookings];
    await _storage.saveBookings(bookings);
    await _supabaseService.saveBooking(booking);

    if (itineraryId == null) {
      await clearCart();
    }

    state = state.copyWith(bookings: bookings, errorMessage: null);
    return booking;
  }

  Future<PaymentRecord> checkoutBooking({
    required String bookingId,
    required String method,
    bool forceFailure = false,
  }) async {
    final booking = state.bookings.firstWhere(
      (item) => item.id == bookingId,
      orElse: () => throw Exception('Booking not found.'),
    );

    final payment = await _paymentGateway.pay(
      booking: booking,
      method: method,
      forceFailure: forceFailure,
    );

    final updatedBooking = booking.copyWith(
      paymentStatus: payment.status,
      status: payment.status == PaymentStatus.success
          ? BookingStatus.confirmed
          : BookingStatus.pendingPayment,
    );

    final bookings = state.bookings
        .map((item) => item.id == bookingId ? updatedBooking : item)
        .toList();
    final payments = [payment, ...state.payments];

    await _storage.saveBookings(bookings);
    await _storage.savePayments(payments);
    await _supabaseService.saveBooking(updatedBooking);
    await _supabaseService.savePayment(payment);

    state = state.copyWith(bookings: bookings, payments: payments);
    return payment;
  }

  Future<void> signOut() async {
    await _supabaseService.signOut();
    await _storage.saveCurrentUser(null);
    state = state.copyWith(currentUser: null, selectedItineraryId: null);
  }

  String _buildId(String prefix) {
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(9999)}';
  }
}
