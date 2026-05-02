class AppConstants {
  // App info
  static const String appName = 'SiagaID';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Sistem Mitigasi Bencana Gempa Bumi';

  // Cache
  static const int maxCachedEarthquakes = 100;
  static const String lastSyncTimestampKey = 'last_sync_timestamp';
  static const String fcmTokenKey = 'fcm_token';
  static const String userLatitudeKey = 'user_latitude';
  static const String userLongitudeKey = 'user_longitude';

  // Earthquake
  static const double significantMagnitude = 5.0;
  static const double defaultSearchRadiusKm = 10.0;
  static const double extendedSearchRadiusKm = 25.0;
  static const int defaultPageSize = 20;

  // Map
  static const double defaultMapZoom = 5.0;
  static const double detailMapZoom = 10.0;
  static const double indonesiaCenterLat = -2.5;
  static const double indonesiaCenterLon = 118.0;

  // Duration
  static const Duration refreshInterval = Duration(seconds: 60);
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration snackBarDuration = Duration(seconds: 3);
}
