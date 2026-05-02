import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/notification/domain/repositories/device_repository.dart';

class RegisterDevice {
  final DeviceRepository repository;

  RegisterDevice(this.repository);

  Future<Either<Failure, void>> call(String fcmToken) {
    return repository.registerDevice(fcmToken);
  }
}
