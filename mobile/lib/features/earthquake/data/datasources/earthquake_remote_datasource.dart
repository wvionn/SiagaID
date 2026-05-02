import 'package:siagaid/core/constants/api_constants.dart';
import 'package:siagaid/core/error/exceptions.dart';
import 'package:siagaid/core/network/dio_client.dart';
import 'package:siagaid/features/earthquake/data/models/earthquake_model.dart';

abstract class EarthquakeRemoteDataSource {
  /// Fetches list of earthquakes from the API
  Future<List<EarthquakeModel>> getEarthquakes({
    double? minMagnitude,
    double? maxMagnitude,
    DateTime? startTime,
    DateTime? endTime,
    int? limit,
    int? offset,
  });

  /// Fetches a single earthquake by ID
  Future<EarthquakeModel> getEarthquakeById(String id);
}

class EarthquakeRemoteDataSourceImpl implements EarthquakeRemoteDataSource {
  final DioClient _dioClient;

  EarthquakeRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<EarthquakeModel>> getEarthquakes({
    double? minMagnitude,
    double? maxMagnitude,
    DateTime? startTime,
    DateTime? endTime,
    int? limit,
    int? offset,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (minMagnitude != null) queryParams['min_magnitude'] = minMagnitude;
      if (maxMagnitude != null) queryParams['max_magnitude'] = maxMagnitude;
      if (startTime != null) queryParams['start_time'] = startTime.toIso8601String();
      if (endTime != null) queryParams['end_time'] = endTime.toIso8601String();
      if (limit != null) queryParams['limit'] = limit;
      if (offset != null) queryParams['offset'] = offset;

      final response = await _dioClient.get(
        ApiConstants.earthquakes,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return data.map((json) => EarthquakeModel.fromJson(json)).toList();
        }
        // Handle wrapped response
        if (data is Map<String, dynamic> && data.containsKey('data')) {
          final list = data['data'] as List;
          return list.map((json) => EarthquakeModel.fromJson(json)).toList();
        }
        return [];
      } else {
        throw ServerException('Failed to fetch earthquakes: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to fetch earthquakes: $e');
    }
  }

  @override
  Future<EarthquakeModel> getEarthquakeById(String id) async {
    try {
      final response = await _dioClient.get(ApiConstants.earthquakeById(id));

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data.containsKey('data')) {
            return EarthquakeModel.fromJson(data['data']);
          }
          return EarthquakeModel.fromJson(data);
        }
        throw ServerException('Invalid response format');
      } else if (response.statusCode == 404) {
        throw NotFoundException('Earthquake not found');
      } else {
        throw ServerException('Failed to fetch earthquake: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException || e is NotFoundException) rethrow;
      throw ServerException('Failed to fetch earthquake: $e');
    }
  }
}
