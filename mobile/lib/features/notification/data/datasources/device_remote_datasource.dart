import 'package:siagaid/core/constants/api_constants.dart';
import 'package:siagaid/core/error/exceptions.dart';
import 'package:siagaid/core/network/dio_client.dart';

abstract class DeviceRemoteDataSource {
  Future<void> registerDevice(String fcmToken);
  Future<void> unregisterDevice(String fcmToken);
}

class DeviceRemoteDataSourceImpl implements DeviceRemoteDataSource {
  final DioClient _dioClient;

  DeviceRemoteDataSourceImpl(this._dioClient);

  @override
  Future<void> registerDevice(String fcmToken) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.deviceRegister,
        data: {'fcm_token': fcmToken},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
            'Failed to register device: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to register device: $e');
    }
  }

  @override
  Future<void> unregisterDevice(String fcmToken) async {
    try {
      final response = await _dioClient.delete(
        ApiConstants.deviceUnregister,
        data: {'fcm_token': fcmToken},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
            'Failed to unregister device: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to unregister device: $e');
    }
  }
}
