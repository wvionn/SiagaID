import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:siagaid/core/error/failures.dart';

class GetUserLocation {
  Future<Either<Failure, Position>> call() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const Left(
          LocationFailure('Layanan lokasi tidak aktif. Mohon aktifkan GPS Anda.'),
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const Left(
            LocationFailure('Izin lokasi ditolak. Diperlukan untuk mencari titik evakuasi.'),
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const Left(
          LocationFailure(
            'Izin lokasi ditolak secara permanen. Mohon aktifkan di pengaturan.',
          ),
        );
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return Right(position);
    } catch (e) {
      return Left(LocationFailure('Gagal mendapatkan lokasi: $e'));
    }
  }
}
