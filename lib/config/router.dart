import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/pages/auth_page.dart';
import '../features/auth/pages/interests_page.dart';
import '../features/bookings/pages/booking_cart_page.dart';
import '../features/bookings/pages/bookings_page.dart';
import '../features/favorites/pages/favorites_page.dart';
import '../features/governorates/pages/governorate_detail_page.dart';
import '../features/governorates/pages/governorates_page.dart';
import '../features/home/pages/home_page.dart';
import '../features/home/pages/onboarding_page.dart';
import '../features/home/pages/splash_page.dart';
import '../features/payments/pages/payment_page.dart';
import '../features/planner/pages/itinerary_page.dart';
import '../features/planner/pages/planner_page.dart';
import '../features/places/pages/place_detail_page.dart';
import '../features/profile/pages/profile_page.dart';
import '../features/shell/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => AuthPage(
          initialMode: state.uri.queryParameters['mode'] == 'signup'
              ? AuthMode.signUp
              : AuthMode.signIn,
        ),
      ),
      GoRoute(
        path: '/interests',
        builder: (context, state) => const InterestsPage(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(
            location: state.uri.toString(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/explore',
            builder: (context, state) => GovernoratesPage(
              initialTheme: state.uri.queryParameters['theme'],
            ),
          ),
          GoRoute(
            path: '/planner',
            builder: (context, state) => const PlannerPage(),
          ),
          GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritesPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
      GoRoute(
        path: '/bookings',
        builder: (context, state) => const BookingsPage(),
      ),
      GoRoute(
        path: '/governorate/:slug',
        builder: (context, state) => GovernorateDetailPage(
          slug: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: '/place/:id',
        builder: (context, state) => PlaceDetailPage(
          placeId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/itinerary/:id',
        builder: (context, state) => ItineraryPage(
          itineraryId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/booking-cart',
        builder: (context, state) => const BookingCartPage(),
      ),
      GoRoute(
        path: '/payment/:bookingId',
        builder: (context, state) => PaymentPage(
          bookingId: state.pathParameters['bookingId'] ?? '',
        ),
      ),
    ],
  );
});
