import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';

class LocalStorageService {
  static const _currentUserKey = 'hkeyetna_current_user';
  static const _accountsKey = 'hkeyetna_accounts';
  static const _favoritesKey = 'hkeyetna_favorites';
  static const _cartKey = 'hkeyetna_cart';
  static const _itinerariesKey = 'hkeyetna_itineraries';
  static const _bookingsKey = 'hkeyetna_bookings';
  static const _paymentsKey = 'hkeyetna_payments';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<void> saveCurrentUser(AppUser? user) async {
    final prefs = await _prefs;
    if (user == null) {
      await prefs.remove(_currentUserKey);
      return;
    }
    await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
  }

  Future<AppUser?> loadCurrentUser() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_currentUserKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return AppUser.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map<String, dynamic>),
    );
  }

  Future<List<LocalAuthAccount>> loadAccounts() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => LocalAuthAccount.fromJson(
            Map<String, dynamic>.from(item as Map<String, dynamic>),
          ),
        )
        .toList();
  }

  Future<void> upsertAccount(LocalAuthAccount account) async {
    final prefs = await _prefs;
    final accounts = await loadAccounts();
    final existingIndex = accounts.indexWhere(
      (item) => item.user.email.toLowerCase() == account.user.email.toLowerCase(),
    );

    if (existingIndex == -1) {
      accounts.add(account);
    } else {
      accounts[existingIndex] = account;
    }

    await prefs.setString(
      _accountsKey,
      jsonEncode(accounts.map((item) => item.toJson()).toList()),
    );
  }

  Future<LocalAuthAccount?> findAccountByEmail(String email) async {
    final accounts = await loadAccounts();
    final normalizedEmail = email.trim().toLowerCase();
    for (final account in accounts) {
      if (account.user.email.trim().toLowerCase() == normalizedEmail) {
        return account;
      }
    }
    return null;
  }

  Future<void> saveFavoritePlaceIds(List<String> favoritePlaceIds) async {
    final prefs = await _prefs;
    await prefs.setStringList(_favoritesKey, favoritePlaceIds);
  }

  Future<List<String>> loadFavoritePlaceIds() async {
    final prefs = await _prefs;
    return prefs.getStringList(_favoritesKey) ?? const [];
  }

  Future<void> saveCartPlaceIds(List<String> cartPlaceIds) async {
    final prefs = await _prefs;
    await prefs.setStringList(_cartKey, cartPlaceIds);
  }

  Future<List<String>> loadCartPlaceIds() async {
    final prefs = await _prefs;
    return prefs.getStringList(_cartKey) ?? const [];
  }

  Future<void> saveItineraries(List<Itinerary> itineraries) async {
    final prefs = await _prefs;
    await prefs.setString(
      _itinerariesKey,
      jsonEncode(itineraries.map((item) => item.toJson()).toList()),
    );
  }

  Future<List<Itinerary>> loadItineraries() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_itinerariesKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => Itinerary.fromJson(
            Map<String, dynamic>.from(item as Map<String, dynamic>),
          ),
        )
        .toList();
  }

  Future<void> saveBookings(List<Booking> bookings) async {
    final prefs = await _prefs;
    await prefs.setString(
      _bookingsKey,
      jsonEncode(bookings.map((item) => item.toJson()).toList()),
    );
  }

  Future<List<Booking>> loadBookings() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_bookingsKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => Booking.fromJson(
            Map<String, dynamic>.from(item as Map<String, dynamic>),
          ),
        )
        .toList();
  }

  Future<void> savePayments(List<PaymentRecord> payments) async {
    final prefs = await _prefs;
    await prefs.setString(
      _paymentsKey,
      jsonEncode(payments.map((item) => item.toJson()).toList()),
    );
  }

  Future<List<PaymentRecord>> loadPayments() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_paymentsKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => PaymentRecord.fromJson(
            Map<String, dynamic>.from(item as Map<String, dynamic>),
          ),
        )
        .toList();
  }
}
