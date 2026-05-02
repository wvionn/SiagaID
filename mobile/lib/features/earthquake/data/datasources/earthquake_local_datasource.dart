import 'package:shared_preferences/shared_preferences.dart';
import 'package:siagaid/core/error/exceptions.dart';
import 'package:siagaid/features/earthquake/data/models/earthquake_model.dart';
import 'dart:convert';

abstract class EarthquakeLocalDataSource {
  /// Gets cached list of earthquakes
  Future<List<EarthquakeModel>> getCachedEarthquakes();

  /// Caches list of earthquakes
  Future<void> cacheEarthquakes(List<EarthquakeModel> earthquakes);

  /// Gets last sync timestamp
  Future<DateTime?> getLastSyncTimestamp();

  /// Updates last sync timestamp
  Future<void> updateLastSyncTimestamp(DateTime timestamp);
}

class EarthquakeLocalDataSourceImpl implements EarthquakeLocalDataSource {
  final SharedPreferences _sharedPreferences;

  static const String _cachedEarthquakesKey = 'cached_earthquakes';
  static const String _lastSyncKey = 'last_sync_timestamp';
  static const int _maxCachedItems = 100;

  EarthquakeLocalDataSourceImpl(this._sharedPreferences);

  @override
  Future<List<EarthquakeModel>> getCachedEarthquakes() async {
    try {
      final jsonString = _sharedPreferences.getString(_cachedEarthquakesKey);
      if (jsonString == null) return [];

      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((item) => EarthquakeModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheException('Failed to get cached earthquakes: $e');
    }
  }

  @override
  Future<void> cacheEarthquakes(List<EarthquakeModel> earthquakes) async {
    try {
      // Limit to max cached items
      final limited = earthquakes.take(_maxCachedItems).toList();
      final jsonList = limited.map((e) => e.toJson()).toList();
      final jsonString = json.encode(jsonList);

      await _sharedPreferences.setString(_cachedEarthquakesKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to cache earthquakes: $e');
    }
  }

  @override
  Future<DateTime?> getLastSyncTimestamp() async {
    final timestamp = _sharedPreferences.getString(_lastSyncKey);
    if (timestamp == null) return null;
    return DateTime.tryParse(timestamp);
  }

  @override
  Future<void> updateLastSyncTimestamp(DateTime timestamp) async {
    await _sharedPreferences.setString(
      _lastSyncKey,
      timestamp.toIso8601String(),
    );
  }
}
