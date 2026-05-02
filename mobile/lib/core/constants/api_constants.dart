class ApiConstants {
  // Base paths
  static const String apiV1 = '/api/v1';

  // Earthquake endpoints
  static const String earthquakes = '$apiV1/earthquakes';
  static String earthquakeById(String id) => '$earthquakes/$id';
  static String earthquakeRisk(String id) => '$earthquakes/$id/risk';

  // Evacuation endpoints
  static const String evacuationPoints = '$apiV1/evacuation-points';
  static const String evacuationNearest = '$evacuationPoints/nearest';

  // Device endpoints
  static const String deviceRegister = '$apiV1/devices/register';
  static const String deviceUnregister = '$apiV1/devices/unregister';

  // Health check
  static const String health = '/health';
}
