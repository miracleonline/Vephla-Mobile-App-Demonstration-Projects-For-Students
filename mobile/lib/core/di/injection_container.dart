import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../network/api_service.dart';

import '../../features/dashboard/domain/repositories/dashboard_repository.dart';

import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Register the shared HTTP client.
  getIt.registerLazySingleton<http.Client>(
    () => http.Client(),
  );

  // Register the API service.
  getIt.registerLazySingleton<ApiService>(
    () => ApiService(getIt<http.Client>()),
  );

  // Register secure storage.
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  // Register the dashboard repository.
  getIt.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(
      apiService: getIt<ApiService>(),
    ),
  );

  // Register the authentication repository.
  getIt.registerLazySingleton<AuthRepositoryImpl>(
    () => AuthRepositoryImpl(
      apiService: getIt<ApiService>(),
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );

  // Connect automatic token refresh to the authentication repository.
  getIt<ApiService>().setRefreshTokenHandler(
    getIt<AuthRepositoryImpl>().refreshAccessToken,
  );
}