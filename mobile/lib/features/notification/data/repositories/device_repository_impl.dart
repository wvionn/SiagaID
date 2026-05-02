import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/exceptions.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/notification/data/datasources/device_remote_datasource.dart';
import 'package:siagaid/features/notification/domain/repositories/device_repository.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final DeviceRemoteDataSource remoteDataSource;

  DeviceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, void>> registerDevice(String fcmToken) async {
    try {
      await remoteDataSource.registerDevice(fcmToken);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> unregisterDevice(String fcmToken) async {
    try {
      await remoteDataSource.unregisterDevice(fcmToken);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
}
