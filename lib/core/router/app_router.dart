import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/accommodation/screens/accommodation_detail_screen.dart';
import '../../features/destination/screens/destination_list_screen.dart';
import '../../features/destination/screens/destination_detail_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/favorite/screens/favorite_screen.dart';
import '../../features/review/screens/review_screen.dart';
import '../../features/account/screens/account_screen.dart';
import '../../features/search/screens/search_results_screen.dart';
import '../../features/review/screens/detail_reviews_screen.dart';
import '../../features/review/screens/my_reviews_screen.dart';
import '../../features/account/screens/profile_screen.dart';
import '../../features/account/screens/edit_profile_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/accommodations/:slug',
        name: 'accommodation-detail',
        builder: (context, state) {
          final slug = state.pathParameters['slug']!;
          return AccommodationDetailScreen(slug: slug);
        },
      ),
      GoRoute(
        path: '/destinations',
        name: 'destinations',
        builder: (context, state) => const DestinationListScreen(),
      ),
      GoRoute(
        path: '/destinations/:slug',
        name: 'destination-detail',
        builder: (context, state) =>
            DestinationDetailScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/favorites',
        name: 'favorites',
        builder: (context, state) => const FavoriteScreen(),
      ),
      GoRoute(
        path: '/reviews/:slug',
        name: 'write-review',
        builder: (context, state) {
          final slug = state.pathParameters['slug']!;
          final extra = state.extra as Map<String, dynamic>?;
          return ReviewScreen(
            slug: slug,
            reviewId: extra?['reviewId'],
            initialRating: extra?['initialRating'],
            initialComment: extra?['initialComment'],
            existingPhotos: List<String>.from(extra?['existingPhotos'] ?? []),
          );
        },
      ),
      GoRoute(
        path: '/account',
        name: 'account',
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        name: 'edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/search/results',
        name: 'search-results',
        builder: (context, state) {
          final query = state.uri.queryParameters['q'] ?? '';
          return SearchResultsScreen(query: query);
        },
      ),
      GoRoute(
        path: '/accommodations/:slug/reviews',
        name: 'detail-reviews',
        builder: (context, state) =>
            DetailReviewsScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: '/my-reviews',
        name: 'my-reviews',
        builder: (context, state) => const MyReviewsScreen(),
      ),
    ],
  );
});
