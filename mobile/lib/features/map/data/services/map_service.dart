import 'package:siagaid/core/config/app_config.dart';

class MapService {
  /// Get the OpenStreetMap tile URL
  static String get tileUrl => AppConfig.osmTileUrl;

  /// Get the user agent for OSM requests
  static String get userAgent => AppConfig.osmUserAgent;

  /// Default map attribution
  static const String attribution = '© OpenStreetMap contributors';
}
