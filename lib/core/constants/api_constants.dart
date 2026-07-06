class ApiConstants {
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';
  // 10.0.2.2 = localhost dari Android emulator

  // Auth
  static const String googleLogin = '/auth/google';
  static const String logout = '/logout';

  // Home
  static const String home = '/home';

  // Accommodations
  static const String accommodations = '/accommodations';

  // Destinations
  static const String destinations = '/destinations';

  // Search
  static const String search = '/search';
  static const String searchSuggest = '/search/suggest';

  // Reviews
  static const String myReviews = '/reviews/mine';

  // Favorites
  static const String favorites = '/favorites';
  static const String favoritesToggle = '/favorites/toggle';

  // Profile
  static const String profile = '/profile';
  static const String profileUpdate = '/profile/update';

  // OTA
  static const String otaRedirect = '/redirect/ota';
}
