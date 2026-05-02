import 'package:siagaid/core/constants/api_constants.dart';
import 'package:siagaid/core/error/exceptions.dart';
import 'package:siagaid/core/network/dio_client.dart';
import 'package:siagaid/features/evacuation/data/models/evacuation_point_model.dart';

abstract class EvacuationRemoteDataSource {
  Future<List<EvacuationPointModel>> findNearestPoints({
    required double latitude,
    required double longitude,
  });
}

class EvacuationRemoteDataSourceImpl implements EvacuationRemoteDataSource {
  final DioClient _dioClient;

  EvacuationRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<EvacuationPointModel>> findNearestPoints({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiConstants.evacuationNearest,
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return data
              .map((json) => EvacuationPointModel.fromJson(json))
              .toList();
        }
        if (data is Map<String, dynamic> && data.containsKey('data')) {
          final list = data['data'] as List;
          return list
              .map((json) => EvacuationPointModel.fromJson(json))
              .toList();
        }
        return [];
      } else {
        throw ServerException(
            'Failed to fetch evacuation points: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to fetch evacuation points: $e');
    }
  }
}
