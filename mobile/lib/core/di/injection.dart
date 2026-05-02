import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siagaid/core/network/dio_client.dart';

// Earthquake feature
import 'package:siagaid/features/earthquake/data/datasources/earthquake_local_datasource.dart';
import 'package:siagaid/features/earthquake/data/datasources/earthquake_remote_datasource.dart';
import 'package:siagaid/features/earthquake/data/repositories/earthquake_repository_impl.dart';
import 'package:siagaid/features/earthquake/domain/repositories/earthquake_repository.dart';
import 'package:siagaid/features/earthquake/domain/usecases/get_earthquakes.dart';
import 'package:siagaid/features/earthquake/domain/usecases/get_earthquake_detail.dart';
import 'package:siagaid/features/earthquake/domain/usecases/refresh_earthquakes.dart';
import 'package:siagaid/features/earthquake/presentation/bloc/earthquake_list/earthquake_list_bloc.dart';
import 'package:siagaid/features/earthquake/presentation/bloc/earthquake_detail/earthquake_detail_bloc.dart';

// Risk feature
import 'package:siagaid/features/risk/data/datasources/risk_remote_datasource.dart';
import 'package:siagaid/features/risk/data/repositories/risk_repository_impl.dart';
import 'package:siagaid/features/risk/domain/repositories/risk_repository.dart';
import 'package:siagaid/features/risk/domain/usecases/get_risk_assessment.dart';
import 'package:siagaid/features/risk/presentation/bloc/risk_bloc.dart';

// Evacuation feature
import 'package:siagaid/features/evacuation/data/datasources/evacuation_remote_datasource.dart';
import 'package:siagaid/features/evacuation/data/repositories/evacuation_repository_impl.dart';
import 'package:siagaid/features/evacuation/domain/repositories/evacuation_repository.dart';
import 'package:siagaid/features/evacuation/domain/usecases/find_nearest_evacuation_points.dart';
import 'package:siagaid/features/evacuation/presentation/bloc/evacuation_bloc.dart';

// Map feature
import 'package:siagaid/features/map/domain/usecases/get_user_location.dart';
import 'package:siagaid/features/map/presentation/bloc/map_bloc.dart';

// Notification feature
import 'package:siagaid/features/notification/data/datasources/device_remote_datasource.dart';
import 'package:siagaid/features/notification/data/repositories/device_repository_impl.dart';
import 'package:siagaid/features/notification/domain/repositories/device_repository.dart';
import 'package:siagaid/features/notification/domain/usecases/register_device.dart';
import 'package:siagaid/features/notification/services/fcm_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //=== External ===
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => DioClient());
  sl.registerLazySingleton(() => FirebaseMessaging.instance);

  //=== Data Sources ===
  // Earthquake
  sl.registerLazySingleton<EarthquakeRemoteDataSource>(
    () => EarthquakeRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<EarthquakeLocalDataSource>(
    () => EarthquakeLocalDataSourceImpl(sl()),
  );
  // Risk
  sl.registerLazySingleton<RiskRemoteDataSource>(
    () => RiskRemoteDataSourceImpl(sl()),
  );
  // Evacuation
  sl.registerLazySingleton<EvacuationRemoteDataSource>(
    () => EvacuationRemoteDataSourceImpl(sl()),
  );
  // Device
  sl.registerLazySingleton<DeviceRemoteDataSource>(
    () => DeviceRemoteDataSourceImpl(sl()),
  );

  //=== Repositories ===
  sl.registerLazySingleton<EarthquakeRepository>(
    () => EarthquakeRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<RiskRepository>(
    () => RiskRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<EvacuationRepository>(
    () => EvacuationRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<DeviceRepository>(
    () => DeviceRepositoryImpl(remoteDataSource: sl()),
  );

  //=== Use Cases ===
  sl.registerLazySingleton(() => GetEarthquakes(sl()));
  sl.registerLazySingleton(() => GetEarthquakeDetail(sl()));
  sl.registerLazySingleton(() => RefreshEarthquakes(sl()));
  sl.registerLazySingleton(() => GetRiskAssessment(sl()));
  sl.registerLazySingleton(() => FindNearestEvacuationPoints(sl()));
  sl.registerLazySingleton(() => GetUserLocation());
  sl.registerLazySingleton(() => RegisterDevice(sl()));

  //=== BLoCs ===
  sl.registerFactory(
    () => EarthquakeListBloc(getEarthquakes: sl()),
  );
  sl.registerFactory(
    () => EarthquakeDetailBloc(
      getEarthquakeDetail: sl(),
      getRiskAssessment: sl(),
    ),
  );
  sl.registerFactory(
    () => RiskBloc(getRiskAssessment: sl()),
  );
  sl.registerFactory(
    () => EvacuationBloc(findNearestEvacuationPoints: sl()),
  );
  sl.registerFactory(
    () => MapBloc(getUserLocation: sl()),
  );

  //=== Services ===
  sl.registerLazySingleton(
    () => FCMService(
      messaging: sl(),
      registerDevice: sl(),
      prefs: sl(),
    ),
  );
}
