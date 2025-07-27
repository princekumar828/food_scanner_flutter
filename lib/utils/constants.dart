class AppConstants {
  // API Configuration
  static const String baseUrl = 'https://food-scanner-api-578854034812.us-central1.run.app';
  static const String analyzeEndpoint = '/analyze-food';

  // Hive Box Names
  static const String scanHistoryBox = 'scan_history';
  static const String preferencesBox = 'preferences';

  // Animation Durations
  static const Duration splashDuration = Duration(seconds: 3);
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration loadingDuration = Duration(milliseconds: 1500);

  // UI Constants
  static const double borderRadius = 20.0;
  static const double cardElevation = 8.0;
  static const double horizontalPadding = 20.0;
  static const double verticalPadding = 16.0;

  // Camera Settings
  static const double cameraOverlayOpacity = 0.5;
  static const double scanAreaSize = 250.0;

  // Asset Paths
  static const String logoPath = 'assets/images/logo.png';
  static const String splashAnimationPath = 'assets/animations/splash.json';
  static const String scanningAnimationPath = 'assets/animations/scanning.json';
  static const String loadingAnimationPath = 'assets/animations/loading.json';

  // Colors
  static const int primaryColorValue = 0xFF4CAF50;
  static const int accentColorValue = 0xFF8BC34A;
  static const int backgroundColorValue = 0xFFF5F5F5;
}
