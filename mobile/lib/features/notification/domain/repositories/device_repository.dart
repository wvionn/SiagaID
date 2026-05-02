import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';

abstract class DeviceRepository {
  Future<Either<Failure, void>> registerDevice(String fcmToken);
  Future<Either<Failure, void>> unregisterDevice(String fcmToken);
}
